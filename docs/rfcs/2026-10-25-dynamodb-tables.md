# RFC: DynamoDB Tables for the Expanded SkillTrack Data Model

| Field | Value |
| --- | --- |
| Author | Kyohei Yamaguchi |
| Date | 2026-10-25 |
| Status | Proposed |
| Decision Date | |
| Deciders | |
| Superseded By | |

## Problem and Context

SkillTrack records nursing students' skill check-offs and their drug cards. The team has agreed to keep AWS as the backend, and we plan to inherit last year's request path from the [OHSU-SkillTrack](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack) repository: the app calls API Gateway, Cognito authorizes the call, and a Lambda function reads or writes DynamoDB ([`template.yaml`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml)). That path can be reused. The tables cannot. Last year's data lives in one table, `SkillTrackTable`, whose only key is a string partition key named `ID`, with no sort key and no secondary index ([`template.yaml`, lines 32–45](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml#L32-L45)). So the handlers nest related data inside one item: adding a student copies the course's skill list under `Courses.<courseId>.Skills` ([`AddStudentToCourse/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddStudentToCourse/app.py)), a check-off sets `CheckedOff` inside that copy ([`CheckStudentOff/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/CheckStudentOff/app.py)), and a drug card is one flat map in `USER_RESOURCES_FOR#<email>` ([`AddDrugCardToUser/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddDrugCardToUser/app.py)).

In Sprint 1 the team agreed on a larger logical model with 13 entities ([`docs/Sprint1_ER_Summary.md`](https://github.com/kviderae/SkillTrack/blob/main/docs/Sprint1_ER_Summary.md)), and it needs three things the old table cannot hold. Skills are one shared catalog, and a pass belongs to a student and a skill rather than a course, so a Pain Assessment pass in NRS 210 also counts in NRS 211. Enrollment, teaching assignments, and the skills each course requires are separate many-to-many links. A drug card is split into the drug, a student-named patient case, and the notes for that drug in that case, following Marina's document ([`Drug Card Split into Drug and Cases`](https://docs.google.com/document/d/1Afppi1xzkFVfbWVSd2xD5aohUArF1g1IBkGuOb1DcIo/edit?usp=drive_link)).

The decision is how to map those 13 logical entities onto physical DynamoDB tables and keys. It is hard to reverse: DynamoDB cannot change a table's primary key after creation, because `UpdateTable` only changes throughput, indexes, and streams [1]. Every Lambda function is written against those keys, so changing them later means a new table, a data copy, and rewritten queries, and teammates start writing handlers next sprint. Doing nothing keeps the nested maps: a pass stays trapped inside one course, a drug cannot be shared across cases, and each student's item keeps growing toward DynamoDB's 400 KB item limit [2].

## Options

### Option A: One table per feature, with composite keys

DynamoDB is not a smaller SQL database, so the 13 boxes in the ER diagram are not 13 tables. It has no joins and no foreign keys. A `Query` returns only the items that share one partition key, and AWS's rule is that items read together should be stored together [3][4]. A screen that shows a drug, its patient cases, and the notes for each pairing would otherwise make three requests and join them in Python. Putting those items under one partition key makes that screen one `Query`. Items that no screen reads together, such as a course roster and a drug card, stay in different tables: one table for every entity type has a steep learning curve and makes a key mistake affect every feature [4][5].

The features in SkillTrack fall into six groups, so this option creates six tables. A sort-key prefix names the entity type inside a group. `UsersTable` and `TokensTable` hold one entity each, so they need no sort key.

| Table | Feature | Entities | Partition key | Sort key |
| --- | --- | --- | --- | --- |
| `UsersTable` | Sign-in and profile | `USER` | `email` | none |
| `CoursesTable` | Course page and roster | `COURSE`, `ENROLLMENT`, `TEACHES`, `COURSE_SKILL` | `courseId` | `META`, `ENROLL#<email>`, `TEACH#<email>`, `SKILL#<skillId>` |
| `SkillsTable` | Skill list and detail | `SKILL`, `SKILL_PREREQUISITE` | `skillId` | `META`, `PREREQ#<skillId>` |
| `SkillProgressTable` | Progress and check-off | `SKILL_RECORD`, `ATTEMPT` | `userEmail` | `RECORD#<skillId>`, `ATTEMPT#<skillId>#<n>` |
| `DrugCardsTable` | Drug cards | `DRUG`, `PATIENT_CASE`, `DRUG_CASE` | `userEmail` | `DRUG#<drugId>`, `CASE#<caseId>`, `DRUGCASE#<caseId>#<drugId>` |
| `TokensTable` | QR scan | `QR_CODE` | `token` | none, with a TTL on `expiresAt` |

`CoursesTable` also gets one global secondary index on `userEmail`, so a student's courses and an instructor's courses can be listed without a scan.

- Benefit: one `Query` returns the items a screen reads together. Each Lambda function needs permission on one or two tables. DynamoDB enforces uniqueness only on the primary key, and these keys give it for free: `RECORD#<skillId>` cannot repeat under one student, and neither can `DRUGCASE#<caseId>#<drugId>`.
- Cost: the team has to follow the prefixes. A typo stores data no query will find. "One drug per generic name per student" is not a key, so the function checks it before writing. The instructor progress view is still more than one request: one `Query` on `CoursesTable`, then one `Query` per student on `SkillProgressTable`.
- Right when: each screen reads one feature's data, and the team wants the handlers to stay short.

### Option B: One table per entity

Create 13 tables, one for each box in the ER diagram, keyed by the columns the diagram already names. For example, `Enrollment` uses `userEmail` and `courseId`.

- Benefit: the tables match the diagram exactly, and no prefixes are needed.
- Cost: the drug card screen takes the three requests Option A avoids, and the course view touches five tables. `template.yaml` needs 13 table definitions.
- Right when: matching the diagram matters more than the request count.

### Option C: One table for everything

Create one new table with a generic partition key and sort key, plus overloaded secondary indexes, and store all 13 entities in it.

- Benefit: one table to configure, back up, and monitor.
- Cost: course rosters and drug cards share one key space, which is the case Option A keeps apart. A mistake in that key space affects every feature.
- Right when: the team already knows single-table design well.

### Option D: Do nothing

Keep `SkillTrackTable` and its `ID` key, and add new fields to the existing nested maps.

- Benefit: no new tables, and the old handlers keep working.
- Cost: a pass stays inside one course's map, so the shared-skill rule cannot be met. Drug and case data stay one object. Each student's item keeps growing toward 400 KB [2].
- Right when: the partner wants last year's behavior unchanged and no new screen needs the new model.

## Analysis

Performance. Option A makes a feature screen one `Query`, which is the access pattern AWS designs for [3][4]. The instructor view is the exception: one `CoursesTable` query, then one `SkillProgressTable` query per student. I have not measured that. Last year's table was provisioned at 1 read and 1 write capacity unit ([`template.yaml`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml)), so a class of 30 is a guess the verification plan checks. Option B adds requests. Option C does not remove the per-student queries. Option D stays one request and cannot store a pass outside its course.

Complexity. Six prefixed tables are more to learn than Option D's nested maps, and less than Option B's 13 tables or Option C's overloaded keys. AWS describes putting every entity in one table, which is Option C, as a steep learning curve [4][5].

Maintainability. The handbook asks for an entity-relationship diagram, table schemas, and an indexing strategy as separate artifacts [6]. The 13-entity diagram stays the logical model. The six tables and the one `userEmail` index are the physical model. A prefix typo stores an item no query will find, which is the maintainability cost of Option A. Listing every skill is a `Scan` of `SkillsTable`, which is acceptable because the OCNE catalog is well under 100 skills.

Security. All four options store the same student emails, names, and check-off history, and none stores real patient data. The difference is how wide a function's permission is. Option A lets each function be allowed on one or two tables. Option C puts every entity in one table, so a function allowed to write tokens can also write drug cards unless the code checks the sort-key prefix.

Cost. The new tables start empty. Last year's rows are test data, so nothing is migrated. If the partner says those rows matter, moving them is a separate read-only migration, decided in its own RFC. The new names also have to differ from `SkillTrackTable`, because the shared account already has a stack that owns that name ([`docs/old-app-deploy.md`](https://github.com/kviderae/SkillTrack/blob/main/docs/old-app-deploy.md)). All four options stay on DynamoDB, so service price does not separate them.

## Recommendation and Verification Plan

Adopt Option A. Define the six tables and the `userEmail` index in the new `template.yaml`, under names that do not collide with last year's stack.

The decision has failed if any check below fails:

1. **Deploys.** `sam validate` and `sam build` pass with the six tables and the index.
2. **Shared skill.** Seed NRS 210 and NRS 211 with `SKILL#014` (Pain Assessment) in both, and give Marina one `RECORD#014` and one `ATTEMPT#014#1` with result `pass`. Both course progress views show 014 as passed for Marina, and there is exactly one record for her and that skill.
3. **Drug cards in one request.** Seed one student with a drug, a case, and a drug-case note. One `Query` on `userEmail` returns all three.
4. **QR path.** A token in `TokensTable` leads to the student's `UsersTable` profile and the matching `RECORD#<skillId>`.
5. **Roster speed.** With 30 seeded students, the instructor progress view returns in under two seconds. If it does not, add a summary item per course or revisit the progress keys before more handlers depend on them.
6. **No collision.** Deploying the new stack leaves last year's `SkillTrackTable` untouched.

These checks do not exist yet, and the repository has no CI ([`CONTRIBUTION.md`](https://github.com/kviderae/SkillTrack/blob/main/CONTRIBUTION.md)). They are checked on the pull request that adds the six tables, before any handler depends on the keys. Writing checks 2 through 5 as tests against a local or development table is part of accepting this RFC.

## Constraints

**Licensing.** DynamoDB and SAM are AWS services. The Lambda code reaches them through `boto3`, which is under the Apache License 2.0. This decision does not change the application's license.

**Data use.** The tables hold student emails, names, and check-off history. Seed data and fixtures use made-up people. `PATIENT_CASE` stores only a label the student chooses, never real patient information.

**IP.** The skill catalog comes from the partner's OCNE document. This RFC uses its structure and three skill names as examples, not its rubric text.

**Confidentiality.** This draft names no AWS account ID, key, or real student. [`AGENTS.md`](https://github.com/kviderae/SkillTrack/blob/main/AGENTS.md) forbids committing credentials or partner data, and that applies to seed files for these tables.

## Delegation and Validation

- **What you handed to AI tools.** I used an AI assistant to find where last year's handlers read and write `SkillTrackTable`, to collect the AWS guidance cited below, and to draft and shorten this text. I also used it to translate the decision, which I worked out in Japanese, into this English. The table design and the choice of options are mine, made by comparing sample code for Options A and B.
- **What checks made that reasonable.** The repository has no tests, no CI, and no staging environment ([`CONTRIBUTION.md`](https://github.com/kviderae/SkillTrack/blob/main/CONTRIBUTION.md)). The only gate that exists is a teammate's pull request review, under Definition of Done. There is no rollback for a DynamoDB primary key, which is why this stays Proposed until that review. The checks in the verification plan are not built yet, so they are not a gate for this draft.
- **Where you stopped and validated the result yourself, and why those points.** This decision is hard to reverse, so before it leaves Proposed I check the claims the recommendation depends on:
  - [`template.yaml`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/template.yaml): `SkillTrackTable` has only the `ID` key. If it already had a sort key, Option D would be stronger than I claim.
  - [`AddStudentToCourse/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddStudentToCourse/app.py) and [`CheckStudentOff/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/CheckStudentOff/app.py): the check-off really sits under a course. If not, the shared-skill problem is overstated.
  - [`AddDrugCardToUser/app.py`](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack/blob/main/Backend/SkillTrackBackend/AddDrugCardToUser/app.py): a drug card really is one flat map with no case.
  - The AWS pages cited in Option A. I open each one and confirm the wording, because a citation that does not exist fails the assignment.

What is assessed is in the [AI policy](https://capstone.alexulbrich.com/assignments/introduction/#ai-policy-applies-to-every-assignment).

## Decision

Proposed. The team has not decided. Status stays Proposed until the team records the outcome, the date, and who chaired the decision.

## References

1. Amazon Web Services. "UpdateTable." *Amazon DynamoDB API Reference*. https://docs.aws.amazon.com/amazondynamodb/latest/APIReference/API_UpdateTable.html
2. Amazon Web Services. "Service, account, and table quotas in Amazon DynamoDB." *Amazon DynamoDB Developer Guide*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/ServiceQuotas.html
3. Amazon Web Services. "NoSQL design for DynamoDB." *Amazon DynamoDB Developer Guide*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/bp-general-nosql-design.html
4. "Single-table vs. multi-table design in Amazon DynamoDB." *AWS Database Blog*. https://aws.amazon.com/blogs/database/single-table-vs-multi-table-design-in-amazon-dynamodb/
5. Amazon Web Services. "Data modeling foundations in DynamoDB." *Amazon DynamoDB Developer Guide*. https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/data-modeling-foundations.html
6. "Technical Design." *CS Capstone Handbook*. https://capstone.alexulbrich.com/guides/technical-design/
