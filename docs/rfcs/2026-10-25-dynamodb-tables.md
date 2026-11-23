# RFC: Physical Storage for the SkillTrack Data Model

Author: Kyohei Yamaguchi

Date: 2026-10-25

Status: Accepted

Decision Date: 2026-11-21

Deciders: Kyohei Yamaguchi

Superseded By:

## Problem and Context

SkillTrack is an educational portfolio app for OHSU nursing students. Students use it to log skill check offs and drug cards, instructors record check offs for the courses they teach, and an administrator imports users and enrollments from a CSV. The app does not read from or write to other OHSU systems. This RFC is about where this data lives.

When we started on 2026-10-25, the plan was to stay on AWS and build on last year's setup from the [OHSU-SkillTrack](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack) repo: API Gateway, Cognito, and a Lambda function talking to DynamoDB ([`template.yaml`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml)). We can reuse that general pipeline, but the existing table design won't work. `SkillTrackTable` only has a string partition key named `ID`, with no sort key and no secondary indexes ([`template.yaml`, lines 32–45](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml#L32-L45)). The handlers pack related data into nested maps inside a single item: [`AddStudentToCourse/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddStudentToCourse/app.py) copies a course's skill list into `Courses.<courseId>.Skills`, [`CheckStudentOff/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/CheckStudentOff/app.py) flips `CheckedOff` inside that copy, and [`AddDrugCardToUser/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddDrugCardToUser/app.py) saves a drug card as one flat map.

Our updated model needs three things that layout can't handle cleanly. First, skills belong to one shared catalog, and a pass is tied to a student and a skill, so passing Pain Assessment in NRS 210 also counts in NRS 211. Second, enrollments, teaching assignments, and course skill requirements need to be separate links. Third, drug cards split into a drug, a student named patient case, and notes for that specific pair (based on Marina's ["Drug Card Split into Drug and Cases"](https://docs.google.com/document/d/1Afppi1xzkFVfbWVSd2xD5aohUArF1g1IBkGuOb1DcIo/edit?usp=drive_link)). While the initial draft counted 13 entities, the locked model in [`db/schema.sql`](../../db/schema.sql) has 12 tables: users live in `app_user` with a UUID primary key, and there is no skill prerequisite table ([`docs/design.md`](../design.md)).

The real choice here is where these tables live and, if we use DynamoDB, how we design the keys. It's a hard decision to walk back on DynamoDB because `UpdateTable` lets you change throughput, indexes, and streams, not the primary key [1]. Changing keys later means standing up a new table, copying data, and rewriting queries. When the draft was written, no handler in this repo depended on new keys yet. Doing nothing leaves us with nested maps: passes stay stuck inside a single course, drugs can't be shared across cases, and each student's item keeps creeping toward DynamoDB's 400 KB item limit [2].

## Options

### Option A: One table per feature, with composite keys

DynamoDB doesn't do joins or foreign keys, and a `Query` only returns items sharing one partition key. The standard DynamoDB rule of thumb is to store items that get read together in the same place [3][4]. Otherwise, a single drug card screen could take three separate requests. At the same time, rosters and drug cards aren't read together, so keeping them in separate tables makes sense. One table per entity has a steep learning curve, and one bad key affects every feature [4][5]. This option uses six tables. A sort key prefix names the entity. `UsersTable` and `TokensTable` hold one entity each and have no sort key.

| Table | Feature | Entities | Partition key | Sort key |
| --- | --- | --- | --- | --- |
| `UsersTable` | Sign in and profile | `USER` | `email` | none |
| `CoursesTable` | Course page and roster | `COURSE`, `ENROLLMENT`, `TEACHES`, `COURSE_SKILL` | `courseId` | `META`, `ENROLL#<email>`, `TEACH#<email>`, `SKILL#<skillId>` |
| `SkillsTable` | Skill list and detail | `SKILL`, `SKILL_PREREQUISITE` | `skillId` | `META`, `PREREQ#<skillId>` |
| `SkillProgressTable` | Progress and check off | `SKILL_RECORD`, `ATTEMPT` | `userEmail` | `RECORD#<skillId>`, `ATTEMPT#<skillId>#<n>` |
| `DrugCardsTable` | Drug cards | `DRUG`, `PATIENT_CASE`, `DRUG_CASE` | `userEmail` | `DRUG#<drugId>`, `CASE#<caseId>`, `DRUGCASE#<caseId>#<drugId>` |
| `TokensTable` | QR scan | `QR_CODE` | `token` | none, with a TTL on `expiresAt` |

`CoursesTable` also gets a global secondary index on `userEmail`, so one person's courses can be listed without a scan.

Upside: a screen can usually fetch what it needs in one `Query`, functions only need access to one or two tables, and the key structure makes `RECORD#<skillId>` unique per student.

Downside: a typo in a sort key prefix can quietly write data no query finds. Because a generic drug name per student isn't part of the key, the application code has to enforce uniqueness, and the instructor view still takes one query per student.

Best fit: when screens map cleanly to one feature at a time and we want handlers to stay relatively focused.

### Option B: One table per entity

Create 13 separate tables, one for each box in the draft ER diagram, keyed directly by the columns already shown on the diagram (for example, `Enrollment` keyed by `userEmail` and `courseId`).

Upside: the tables line up one to one with the diagram, with no prefix conventions to juggle.

Downside: simple views get chatty. The drug card screen takes the three requests Option A avoids, and the course view spans five tables. We also have to maintain 13 table definitions in [`template.yaml`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml).

Best fit: when matching the diagram directly matters more than keeping request counts low.

### Option C: One table for everything

Put all 13 entities into one new table using generic partition and sort keys along with overloaded secondary indexes.

Upside: only one table to configure, back up, and monitor.

Downside: course rosters and drug cards share the same key space, the exact mix Option A avoids, so a bug or typo in key design can affect the whole app.

Best fit: when the team already has strong single table DynamoDB experience.

### Option D: Do nothing

Leave `SkillTrackTable` and its `ID` key as they are, and tack new fields onto the existing nested maps.

Upside: no new tables, and last year's handlers keep working.

Downside: passes stay trapped inside course maps, which breaks the shared skill rule. Drugs and cases stay tangled in one object, and student items keep growing toward the 400 KB limit [2].

Best fit: when the partner wants last year's behavior left alone and no new screens rely on the updated model.

### Option E: PostgreSQL

Run the 12 tables from [`db/schema.sql`](../../db/schema.sql) in PostgreSQL using the shared local Docker setup described in [`docs/design.md`](../design.md), paired with a Python API using SQL. Once the repo clears OHSU's security review, hosting moves to OHSU servers rather than a personal AWS account.

Upside: shared skill passes become a straightforward join instead of copied data per course. `drug` enforces `UNIQUE (user_id, generic_name)` at the database level, so a duplicate card for the same student and generic name is rejected [7]. Unlike DynamoDB's `UpdateTable` [1], a schema migration can adjust a key later, and `db/schema.sql` is already written and ready to load into local Docker.

Downside: we set aside last year's Lambda handlers and build a Python API, developers run PostgreSQL locally in Docker, and nothing is deployed yet.

Best fit: when screens pull across multiple tables, a uniqueness rule is not the primary key, and no handler in this repo is tied to DynamoDB keys yet.

## Analysis

Performance. Option A is built for single feature `Query` patterns [3][4], though the instructor view still needs one query per student, and I haven't benchmarked it. Last year's table is provisioned at 1 read capacity unit and 1 write capacity unit ([`template.yaml`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml)). Option B multiplies round trips, and Option D can't support a pass outside its course.

Complexity. Six prefixed tables sit in the middle: more to keep straight than Option D, but lighter than Option B's 13 tables or Option C's overloaded keys. AWS notes that one table per entity has a steep learning curve [4][5].

Maintainability. The handbook treats diagrams, schemas, and indexing strategies as separate artifacts [6]. Our logical model is the 12 table diagram in [`docs/diagrams/skilltrack-er.png`](../diagrams/skilltrack-er.png). Under DynamoDB, the physical model would have been six tables plus a `userEmail` index, and a prefix typo would leave an item no query can find. Option E uses the diagram's table names, so a later migration can change one of them. A `Scan` for the skill list matters only on DynamoDB, and the catalog is under 100 skills.

Another database. Options A through D stay on DynamoDB. The course progress view in [`docs/design.md`](../design.md) brings together teaching assignments, enrollments, course skills, records, and attempts. Without joins, Option A queries once per student. Option E can express that view in SQL. I have not timed either approach.

Concurrent duplicates. In Option A, one generic name per student is not part of the key, so application code has to check it. A DynamoDB condition expression can reject a second write of the same primary key [8]. It does not stop two requests from writing different keys for the same student and generic name. A PostgreSQL unique constraint is violated when more than one row has equal values in every constrained column [7]. `drug` declares `UNIQUE (user_id, generic_name)`, so that second row cannot be stored.

Security. Every option stores student names, emails, and check off history, and none stores real patient data. Option A can limit a function to one or two tables. Option C puts every entity in one table, so a function allowed to write tokens can also write drug cards unless the code checks the prefix. Option E keeps the duplicate drug rule and token expiry in the schema.

Cost. Any new table starts empty, and last year's rows are test data, so nothing is migrated. [`docs/old-app-deploy.md`](../old-app-deploy.md) notes that `SkillTrackTable` already exists in the shared account, so a new DynamoDB table would need a different name. Options A through D stay on DynamoDB, so price does not separate them. I have not priced local Docker against an empty DynamoDB table. Hosting in [`docs/design.md`](../design.md) is OHSU's servers after a security review, not a personal AWS account.

## Recommendation and Verification Plan

Go with Option E. Among the DynamoDB options, Option A is still the strongest fit when a screen reads one feature at a time. It is not the choice here. No handler in this repo depends on DynamoDB keys yet, the progress view spans several tables, and the database can enforce the duplicate drug rule. The team recorded PostgreSQL in [`docs/design.md`](../design.md) and [`db/schema.sql`](../../db/schema.sql).

This decision fails if any check below fails. I own these checks. They run as SQL against the local Docker database on the schema pull request, before an API handler uses the tables. The documentation test does not cover them, and there is no scan endpoint yet.

1. **Schema loads.** [`db/schema.sql`](../../db/schema.sql) creates the 12 tables, including `UNIQUE (user_id, generic_name)` on `drug` and `expires_at timestamptz NOT NULL` on `qr_code`.
2. **Shared skill.** [`db/seed.sql`](../../db/seed.sql) enrolls Marina in NRS 210 and NRS 211 with one `skill_record` for skill `014` and one `pass` attempt. Joining those enrollments to that record shows `014` as passed in both courses, and the record count for that student and skill is one. Two rows would mean the pass was copied per course.
3. **Duplicate drug.** Inserting a second `drug` row with the same `user_id` and `generic_name` fails. If it succeeds, the unique constraint is missing. The draft's six DynamoDB checks would not have caught that.
4. **Token.** Insert a `qr_code` whose `expires_at` is in the past, then select tokens whose `expires_at` is still in the future. The expired token is absent. A `record_id` with no matching `skill_record` fails the foreign key, so a token that does not resolve to a student and a skill cannot be stored. When a scan endpoint exists, it must use the same expiry check. Until then, this query is the check.
5. **Last year's table.** This change does not deploy a stack and does not run `sam delete`. Last year's `SkillTrackTable` stays in place.

## Constraints

**Licensing.** Option E uses PostgreSQL under the PostgreSQL License [9], through the `postgres:17` image in [`docker-compose.yml`](../../docker-compose.yml). That drops DynamoDB, SAM, and `boto3` from this system. `boto3` is Apache License 2.0 and matters only for Options A through D. This decision does not change the application's own license.

**Data use.** The tables store student names, emails, and check off history. Seed data uses fictional `example.com` addresses. `patient_case` stores only a student chosen label, never a real patient's identity. Checks 3 and 4 are there because a duplicate drug card and an expired check off token would store student data wrong.

**IP.** The skill list comes from the partner's OCNE document. This RFC uses its structure and three skill names as examples, not its rubric text.

**Confidentiality.** This RFC names no AWS account ID, key, or real student. [`docs/AGENTS.md`](../AGENTS.md) forbids committing credentials or partner data, and that applies to the seed file.

## Delegation and Validation

**What you handed to AI tools.** For the draft, I used an AI assistant to find where last year's handlers read and write `SkillTrackTable`, to gather the AWS references below, to draft and tighten the prose, and to translate notes I wrote in Japanese. The six table layout and Options A through D came from my comparison of sample code for Options A and B. For this revision I used an AI assistant to translate notes I wrote in Japanese.

**What checks made that reasonable.** The check in [`.github/workflows/blank.yml`](../../.github/workflows/blank.yml) is `python -m unittest discover -s tests -v`. It only checks that required documents exist. It does not load the schema. Under Definition of Done in [`docs/CONTRIBUTION.md`](../CONTRIBUTION.md), one teammate reviews the pull request. There is no application test suite and no staging environment. A DynamoDB primary key cannot be changed in place, which is one reason an editable [`db/schema.sql`](../../db/schema.sql) is the recommendation. Until the API exists, the five checks above are manual SQL on local Docker.

**Where you stopped and validated the result yourself, and why those points.** Choosing the wrong store is costly to undo, and a uniqueness rule that lives only in a handler is easy to skip. I checked [`db/schema.sql`](../../db/schema.sql): `UNIQUE (user_id, generic_name)` on `drug`, and `expires_at timestamptz NOT NULL` on `qr_code`. I checked [`db/seed.sql`](../../db/seed.sql): Marina is in NRS 210 and NRS 211, with one `skill_record` and one `pass` attempt for skill `014`. I checked [`template.yaml`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml): `SkillTrackTable` has only the `ID` key. I checked [`AddStudentToCourse/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddStudentToCourse/app.py), [`CheckStudentOff/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/CheckStudentOff/app.py), and [`AddDrugCardToUser/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddDrugCardToUser/app.py): the check off sits under a course, and a drug card is one flat map. I checked [7] and [8]: a condition expression guards a primary key, not a generic name that is not part of that key. I have not measured query time.

## Decision

Accepted on 2026-11-21. Kyohei Yamaguchi drove the decision. SkillTrack stores the model in PostgreSQL, as specified in [`db/schema.sql`](../../db/schema.sql) and [`docs/design.md`](../design.md). The six table DynamoDB layout is not accepted. No later RFC supersedes this one.

## References

1. Amazon Web Services. "UpdateTable." *Amazon DynamoDB API Reference*. https://docs.aws.amazon.com/amazondynamodb/latest/APIReference/API_UpdateTable.html
2. Amazon Web Services. "Service, account, and table quotas in Amazon DynamoDB." *Amazon DynamoDB Developer Guide*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/ServiceQuotas.html
3. Amazon Web Services. "NoSQL design for DynamoDB." *Amazon DynamoDB Developer Guide*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/bp-general-nosql-design.html
4. "Single-table vs. multi-table design in Amazon DynamoDB." *AWS Database Blog*. https://aws.amazon.com/blogs/database/single-table-vs-multi-table-design-in-amazon-dynamodb/
5. Amazon Web Services. "Data modeling foundations in DynamoDB." *Amazon DynamoDB Developer Guide*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/data-modeling-foundations.html
6. "Technical Design." *CS Capstone Handbook*. https://capstone.alexulbrich.com/guides/technical-design/
7. The PostgreSQL Global Development Group. "Unique Constraints." *PostgreSQL Documentation*. https://www.postgresql.org/docs/current/ddl-constraints.html
8. Amazon Web Services. "DynamoDB condition expression CLI example." *Amazon DynamoDB Developer Guide*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Expressions.ConditionExpressions.html
9. The PostgreSQL Global Development Group. "License." https://www.postgresql.org/about/licence/
