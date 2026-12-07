# Design

## Overview

SkillTrack is a portfolio app for OHSU nursing students (see `docs/requirements.md` for full requirements). Students log skill check-offs and drug cards, instructors track progress in the courses they teach, and an admin uploads people and enrollments via CSV. The app does not connect to OHSU systems.

Sign-in uses email and password for now. The API is Python, and PostgreSQL runs in Docker on the team's machines. Nothing is deployed. Our project partner wants to host our app on their servers, but their IT team has stated they do not have the bandwidth to help us implement this goal for the time being. We've been instructed to develop to "industry security standards" and they will attempt to integrate with their servers after our completed app passes their security review. 

## Architecture

At the highest level (C4 Level 1), SkillTrack is a single system used by students, instructors, and admins, with a roster CSV (`email`, `name`, `course code`) as an input.

![SkillTrack context, C4 level 1. People and a roster CSV meet one SkillTrack box.](<./diagrams/OHSU-SkillTrack-Context Diagram.drawio.png>)

Zooming in (C4 Level 2), the system has three parts connected by clear protocols. Admins upload rosters inside the same app—there is no separate admin website.

![SkillTrack containers, C4 level 2. The Expo app calls the API over HTTPS and JSON. The API uses SQL to reach the database.](<./diagrams/Container Diagram.drawio.png>)

- **Expo app (React Native):** The UI for students, instructors, and admins. For Week 10, the goal is a clear design plan or skeleton rather than an installable build.
- **API:** The only entry point to the data, accepting HTTP requests with JSON and talking to the database over SQL. It is written in Python, and it is not deployed. Last year's handlers in [OHSU-SkillTrack](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack) do not define this contract.
- **Database:** PostgreSQL in Docker, using `db/schema.sql`. The local container is how the team shares one set of rows.

Expected load is a single class roster, so scale is not a concern for this project, and response times will not be measured until the API is running. Passwords are stored as Argon2id hashes, and real patient names are never stored. Student names, emails, and check-off history are sensitive data.

## Interfaces

There is no OpenAPI file yet. Login is the only HTTP contract, and it does not add a session table. JSON keys use the diagram's camelCase names, such as `userID`. SQL names in `db/schema.sql` stay `snake_case`. The API process runs on the host, in a local virtual environment. It reads `SKILLTRACK_DB_HOST`, `SKILLTRACK_DB_PORT`, `SKILLTRACK_DB_USER`, `SKILLTRACK_DB_PASSWORD`, and `SKILLTRACK_DB_NAME` from the environment. For local Docker those values live in `.env`, copied from `.env.example`. The API is not itself a Docker service.

- **Login** is `POST /login`. The body is JSON with `email` and `password`. The API lowercases `email` before lookup, checks the password against the Argon2id hash in `password_hash`, and never stores the raw password. Success is `200` and returns `userID` and `role`. A missing field or a body that is not JSON is `400`. An unknown email, an empty `password_hash`, or a password that does not match is `401` with the same error, so the response does not say which one failed. The example.com users in `db/seed.sql` share one local password so this call can be tried.

Any other path is `404`. A path used with the wrong method is `405`. Login does not remember the caller. A later call that needs the caller waits until this contract says how that caller is identified.

The agreed data rules below still hold:
- A **pass** belongs to a student and a skill, not to a single course enrollment.
- A **drug card** pairs a drug, a student-chosen case label, and notes for that pair.

## Data

The diagram below (C4 Level 4) shows 12 tables. Diagram columns use `camelCase`, while SQL names in `db/schema.sql` use `snake_case` (for example, `APP_USER` maps to `app_user`).

![SkillTrack data model, C4 level 4. Twelve tables for people, skills, check-offs, courses, and drug cards.](./diagrams/skilltrack-er.png)

The database is PostgreSQL, and `db/schema.sql` is the table contract. The DynamoDB layout in [`docs/rfcs/2026-10-25-dynamodb-tables.md`](./rfcs/2026-10-25-dynamodb-tables.md) is not accepted.

Tables store student emails, names, and check-off history. `PATIENT_CASE` stores only a student-chosen label—never a real patient's identity—and practice data uses fictional people.

### How to read the diagram

- Each box is a table, with the table name on top and columns underneath.
- Columns list type, name, key, and notes from left to right.
- **PK (Primary Key):** Uniquely identifies a row. In `APP_USER`, `userID` is a UUID PK; `email` is unique (`UK`), not the PK.
- **FK (Foreign Key):** References another table's PK. Related tables store `userID` rather than email.
- **UK (Unique):** Values cannot repeat, though empty values may repeat. On `APP_USER`, `email` and `external_subject` are unique. `password_hash` may repeat, and it may be empty.
- **Relationships:** A bar means "one," and a crow's foot means "zero or more."
- **tentative:** Marks columns the team has not finalized yet.

### Groups

| Group | Tables | Purpose |
| --- | --- | --- |
| People | `APP_USER` | Students, instructors, and admins |
| Skills | `SKILL` | Shared skill catalog |
| Practice and check-off | `SKILL_RECORD`, `ATTEMPT`, `QR_CODE` | Student skill records, check-off attempts, and check-off QR codes |
| Courses | `COURSE`, `ENROLLMENT`, `TEACHES`, `COURSE_SKILL` | Courses, enrollments, teaching assignments, and required skills per course |
| Drug cards | `DRUG`, `PATIENT_CASE`, `DRUG_CASE` | Drug reference info and per-patient medication notes |

### People: `APP_USER`

Every user has one row in `APP_USER`, identified by `userID` (PK). `role` (`Admin`, `Instructor`, or `Student`) controls which screens a user sees.

`email` is required and unique (`UK`), and admins can search users by name or email. `password_hash` holds an Argon2id hash of the password, never the typed password, and can be empty when there is no local password. `external_subject` is reserved for future SSO (not email) and remains empty until SSO replaces local login.

Admins bulk-import students from a CSV containing `email`, one `name` field, and `course code`, choosing the `term` and `year` on upload. The import splits that name into `first_name` and `last_name`. `APP_USER` has no single name column. The course code matches `course.course_code`, such as `NRS210`, not the display name `NRS 210`. Because the app does not connect to OHSU systems, CSV upload is how rosters enter the system. Term and year live on `ENROLLMENT`, not on the user, so students can practice and pass skills without a cohort year on their profile.

### Skills: `SKILL`

`SKILL` holds the shared catalog of skills, each with a description, category, and tentative fields (`steps`, `rubric`, `requiredLabHours`) awaiting partner confirmation (`requiredLabHours` may stay blank).

Skill IDs are global across the catalog rather than scoped to a course. Following the OCNE document *"OCNE Minimum Skill Year 1_Adapted for Monmouth"* sent by Kirsten, NRS 210 skills are `001–018` and Client Skin Care (the first NRS 211 skill) is `019`.

Students can view and practice any skill, including skills outside their current courses or ahead of earlier skills, since instructors still record passes and there is no prerequisite lock table to maintain manually as skills grow.

### Practice and check-off: `SKILL_RECORD`, `ATTEMPT`, `QR_CODE`

`SKILL_RECORD` tracks one student's work on one skill (one row per student and skill, independent of course enrollment, so out-of-course practice is captured). `labHours` and `preworkComplete` are tentative and separate from `SKILL.requiredLabHours`.

`ATTEMPT` records each check-off (`evaluatedBy`, setting, result: `pass` or `retest`, and feedback). `setting` is required and is `Clinical`, `Skills lab`, or `Simulation`. `evaluatedBy` stores an `APP_USER` id. The check-off screen records an instructor, and the column does not check `role`. A skill counts as passed once it has a `pass` row in `ATTEMPT`.

`QR_CODE` initiates a check-off: a student displays a QR code for a skill record, and when an instructor scans it:
1. The QR token resolves to `recordId`.
2. `recordId` identifies the `SKILL_RECORD` row.
3. That record gives `skillId` and `userID` (the student's `APP_USER` row), so no separate profile QR code is needed.

### Courses: `COURSE`, `ENROLLMENT`, `TEACHES`, `COURSE_SKILL`

- `COURSE`: One row per course, reused across terms rather than duplicated per term. `course_code` is the code, such as `NRS210`. `name` is the label, such as `NRS 210`.
- `ENROLLMENT`: Tracks student course enrollments per term (`Spring`, `Summer`, `Winter`, `Fall`), with PK `(userID, courseId, term, year)`. The CSV upload enrolls students only, so instructors stay off the roster. The table stores `userID` and does not check `role`.
- `TEACHES`: Maps instructors to the courses they teach, since the `Instructor` role alone does not say which courses. The table stores `userID` and does not check `role`.
- `COURSE_SKILL`: Maps required skills to courses and flags whether passing is required (`requiredToPass`). Shared skills keep one ID across courses (for example, Pain Assessment `014` is referenced by both NRS 210 and NRS 211).

Course progress is assembled dynamically rather than stored on course tables:
1. Verify the instructor teaches the course via `TEACHES`.
2. Get enrolled students for the selected term and year via `ENROLLMENT`.
3. Get the course's skills via `COURSE_SKILL`.
4. Look up `SKILL_RECORD` and `ATTEMPT` for each student and skill (no record means not started).

Because passes belong to `(student, skill)`, passing a skill in NRS 210 carries over as passed in NRS 211.

### Drug cards: `DRUG`, `PATIENT_CASE`, `DRUG_CASE`

Based on Marina's *"Drug Card Split into Drug and Cases"*, drug cards separate general drug reference info from patient-specific clinical notes.

- `DRUG`: Stores each student's per-generic-name drug card (generic name, comma-separated trade names and routes, and a tentative single text field for normal dosage range). IV compatibility displays only when `IV` is among the routes.
- `PATIENT_CASE`: Uses a student-chosen label only (such as `"Clinical Week 3 Pt A"`), never real patient data. `active` indicates whether the student is currently caring for the patient to filter active drug cards. Field order is fixed, and Study mode (hiding fields for self-testing) is handled in the UI.
- `DRUG_CASE`: Joins a `DRUG` and a `PATIENT_CASE` (dose, frequency, patient-specific route, onset, peak, duration, mechanism of action, indication/reason, drug interactions, lab effects, patient teaching, pre-administration assessment, hold criteria, and evaluation). Duplicate `(patient, drug)` pairs are disallowed.

## Deployment

Per agreement with Kirsten, the Week 10 target is a running database and API serving requests, with the frontend as a design plan or skeleton (an installable app is out of scope).

The slice that runs is local. PostgreSQL is in Docker, and the Python API serves `POST /login` on `127.0.0.1:8000`. `README.md` is the clean-clone path. Nothing is deployed to OHSU, and a personal AWS account is not the host.

The hosting plan is OHSU's servers, after this repository passes their security review. We plan to request this review after significant development or a traditional handoff if OHSU still does not have the bandwidth to help us before the school year ends. If the review passes, the app is placed on their servers. The app does not read or write OHSU's other systems, so rosters still enter through the CSV. SSO still waits on OHSU IT. Changes are exercised on the local Docker database before that move, and a bad change is reverted by the pull request (`R-2`).

## Security Baseline 
 
With OHSU unable to review the project, the team checks itself against OWASP ASVS Level 1, NIST SP 800-63B (passwords), and the OWASP Top 10 (`R-5`). This table covers the areas that apply to the API at this commit. It is a working checklist, not a full ASVS audit. Update it in each pull request that touches login or student data.
 
| Area | Status | Evidence |
| --- | --- | --- |
| Password storage | Met | Argon2id hashes through `argon2-cffi`. The raw password is never stored. |
| SQL injection | Met | The login query passes values as parameters. No SQL is built from strings. |
| Login failure messages | Partly | Unknown email and wrong password return the same `401`. Unknown emails answer faster because the API skips hashing (`R-6`). |
| Guessing protection (rate limit, lockout) | Not met | None exists (`R-6`). |
| Session or token after login | Not started | Login returns `userID` and `role` only (`R-6`). |
| Role-based access (FR-01, FR-02) | Not started | Login is the only endpoint, so none exposes student data yet. |
| Transport encryption | Not met | Plain HTTP on `127.0.0.1`. HTTPS is required before any shared environment (`R-6`). |
| Input validation and error handling | Partly | Required fields and JSON shape are checked. Bad `Content-Length`, non-UTF-8 bodies, and a missing `.env` value drop the connection, and there is no size limit (`R-6`). |
| Secrets | Partly | `.env` is gitignored and `.env.example` holds placeholders. No scan of the full history has been recorded (`R-5`). |
| Logging and audit | Not met | Request logging is turned off in `api/server.py`, so failed logins are not recorded (`R-5`). |
| Dependencies | Not met | Versions are not pinned in `api/requirements.txt` (`R-5`). |
| Data protection | Met | Seed and test data are synthetic, and no real patient names are stored (DR-01, DR-03). |
 
## Decisions deferred on purpose
 
| Decision | Why it waits | Where it is tracked |
| --- | --- | --- |
| SSO or local email and password | OHSU has not confirmed SSO. Email and password with Argon2id is used meanwhile. | `R-1`, [auth RFC](./rfcs/2026-11-29-authentication-authorization.md) |
| How a call after login identifies the caller | No endpoint needs it yet. The choice depends on the sign-in decision. | Open questions, `R-6` |
| Hosting target and who maintains the app | No OHSU host or recipient is named. | `R-1`, `R-4` |
| QR token rules | Beyond the schema columns, the rules are not settled. | Open questions |
| Skill prerequisite locks | Decided against for now: there is no prerequisite table, and students can open any skill. | Skills section above |

## Open questions

- When will OHSU IT confirm SSO to replace email/password (`password_hash` stays on `APP_USER` until then)?
- Should `SKILL.steps`, `SKILL.rubric`, and `SKILL.requiredLabHours` stay, pending partner confirmation?
- Should `SKILL_RECORD.labHours` and `preworkComplete` stay?
- Should normal dosage range stay a single text field until partner drug card examples show separate adult and child ranges?
- How does a call after login identify the caller? Login does not keep a session. Owner: Marina Moger.
- Beyond pointing to a skill record and expiring, what other requirements apply to QR tokens?
