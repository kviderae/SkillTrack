# SkillTrack Requirements

**Status:** Baseline for team review. Confirm requirements with the team and partner before treating proposed behavior as final.  
**Related design:** [System design and logical data model](./design.md).  
**Decision records:** [RFCs](./rfcs/).  
**Risks:** [risks.md](./risks.md).

Each requirement has an acceptance criterion that says how it is checked. Only FR-18 (sign-in) is implemented so far, and its tests are named. Requirement IDs are never renumbered.

## 1. Problem and scope

**Problem:** OHSU nursing students need one place to track which clinical skills they have practiced and passed, and to organize drug cards. Instructors need to see progress in the courses they teach and record check-off outcomes.

SkillTrack is a planned educational portfolio app for OHSU nursing students. Students use it to track clinical skill practice and check-offs and to organize drug cards. Instructors review progress in courses they teach and record check-off outcomes. An administrator imports people and course enrollments from a CSV file.

The project does **not** read or write OHSU's other systems. Development uses a local Docker database on each teammate's machine. Hosting is undecided because OHSU IT cannot review or host the project (`R-1`), and the app will likely be handed off at the end of the year (`R-4`). The architecture and implementation details described in proposed RFCs are not final decisions.

## 2. User roles

- **Student:** views the skill catalog, tracks their own progress, and manages their drug cards and student-created case labels.
- **Instructor:** reviews progress for courses they teach and records check-off outcomes and feedback.
- **Administrator:** imports user and enrollment information from an approved CSV file.

## 3. Functional requirements

### Accounts and permissions

- **FR-01 — Role-aware access:** The application shall distinguish Student, Instructor, and Admin roles and limit views and actions according to the authenticated user's role.
  - **Acceptance:** A Student who calls an instructor-only action gets `403`. A call with no caller identity gets `401`. Depends on how a later call identifies the caller (open question in [design.md](./design.md)).
- **FR-02 — Protected user data:** A user shall not be able to access or change another user's private data unless their role and assigned responsibilities permit it.
  - **Acceptance:** Student A asking for Student B's records gets `403`. An instructor asking for a student who is not enrolled in a course they teach gets `403`.
- **FR-03 — Account provisioning:** An administrator shall be able to import user and enrollment data from a CSV. The app shall not create or modify records in OHSU systems.
  - **Acceptance:** An admin uploading a CSV with `email`, `name`, and `course code`, plus a chosen `term` and `year`, creates the `APP_USER` and `ENROLLMENT` rows. A non-admin upload gets `403`. The import calls no OHSU system.
- **FR-04 — Validate imports:** The import process shall validate required fields and report invalid rows rather than silently treating malformed input as valid data.
  - **Acceptance:** A file with a missing email or an unknown course code returns an error that names each invalid row and the reason. No row is silently skipped.
- **FR-18 — Sign-in:** A user shall sign in with an email and password. On success the API returns the user's `userID` and `role`. An unknown email and a wrong password return the same error.
  - **Test (CI):** `tests/test_login.py`: `testMissingEmailOrPassword`, `testPasswordCheck`. `tests/test_login_api.py`: `testSeedStudentLogsIn`, `testEmailIsCaseInsensitive`, `testWrongPasswordAndUnknownEmailLookAlike`, `testMissingFieldsAreBadRequest`, `testWrongMethodAndUnknownPath`.

### Skills and student progress

- **FR-05 — Shared skill catalog:** Students shall be able to browse a shared catalog of skills, including each skill's description, category, and rubric where provided.
  - **Acceptance:** The catalog request returns every skill (`001`–`019` in the seed) with description and category. The rubric may be blank.
- **FR-06 — Practice outside enrolled courses:** A student shall be able to view and practice a catalog skill even when the skill is not required by one of their current courses.
  - **Acceptance:** A student who is not in NRS 210 can create a skill record for skill `002`, and it appears in their records.
- **FR-07 — One record per student and skill:** Progress shall be associated with a student and a skill, not solely with a course enrollment. A student's pass for a skill shall be visible anywhere that same skill is required.
  - **Acceptance:** A pass on skill `014` recorded for NRS 210 also shows as passed in the NRS 211 view. The database allows only one `SKILL_RECORD` per student and skill.
- **FR-08 — Check-off history:** The system shall record check-off attempts, including the evaluator, setting, result (pass or retest), and feedback when supplied.
  - **Acceptance:** Recording a check-off adds one `ATTEMPT` row with the evaluator, a setting (`Clinical`, `Skills lab`, or `Simulation`), and a result. A missing setting is rejected. Feedback is optional.
- **FR-09 — Progress status:** The student and authorized instructors shall be able to distinguish a skill that has not been started from one with recorded attempts, and one that has been passed.
  - **Acceptance:** A skill with no record shows "not started." A skill with attempts but no pass shows as attempted. A skill with a `pass` attempt shows as passed.
- **FR-10 — Course skill requirements:** A course view shall identify the skills associated with that course and whether each skill is required to pass.
  - **Acceptance:** Opening NRS 210 lists its skills, each with its `requiredToPass` value.
- **FR-11 — Instructor course scope:** An instructor shall see progress for students enrolled in courses they teach, not unrelated course rosters.
  - **Acceptance:** An instructor who teaches NRS 210 sees its enrolled students. A student enrolled only in NRS 211 does not appear. Asking for a course they do not teach gets `403`.
- **FR-12 — QR-assisted check-off:** The intended workflow allows a student to present a QR code for a skill record and an instructor to use it to find the corresponding student and skill record. Token format, expiration, and scan implementation require a technical decision before implementation.
  - **Acceptance:** Written after the QR token rules are decided (see Open questions).

### Drug cards

- **FR-13 — Drug information:** A student shall be able to organize general information about a drug, such as generic name, trade names, pronunciation, classes, routes, dosage range, IV compatibility, and common side effects where those fields are finalized.
  - **Acceptance:** A student can save a drug card with a generic name. A student has at most one card per generic name. IV compatibility is shown only when `IV` is one of the routes.
- **FR-14 — Student-created case labels:** A student shall be able to create a label to distinguish a clinical case, such as "Clinical Week 3 Pt A."
  - **Acceptance:** Creating a case stores only the label and the `active` flag, and no other patient field.
- **FR-15 — Case-specific notes:** A student shall be able to associate drug information with a case, including dose, frequency, route, reason for use, interactions, relevant lab changes, patient teaching, assessment, hold criteria, and evaluation when those fields are finalized.
  - **Acceptance:** Saving notes for a drug and a case creates one `DRUG_CASE` row holding those fields.
- **FR-16 — Avoid duplicate pairings:** The same drug shall not be added to the same student-created case more than once.
  - **Acceptance:** Adding the same drug to the same case a second time is rejected with an error, and no second row is created.
- **FR-17 — Active case filter:** A student shall be able to mark a case active or inactive and filter drug cards by whether their associated case is active.
  - **Acceptance:** After a case is marked inactive, its drugs no longer appear under the "has an active patient" filter.

## 4. Data and privacy requirements

- **DR-01 — No real patient data:** A case shall contain only a student-created label. The app and development fixtures shall not store real patient names, identifiers, or other identifiable patient information.
  - **Acceptance:** `PATIENT_CASE` in `db/schema.sql` has no patient-identifying columns, and a reviewer checks any change to it against this rule.
- **DR-02 — Protect student information:** Names, email addresses, roles, enrollments, and check-off history shall be treated as sensitive student information and protected from unauthorized access.
  - **Acceptance:** Unauthorized requests for student data get `401` or `403` (FR-02). No response ever contains a password or password hash.
- **DR-03 — Synthetic test data:** Sample data, automated tests, screenshots, and demonstrations shall use made-up people and non-sensitive example data.
  - **Acceptance:** Every email in `db/seed.sql` ends in `@example.com`.
- **DR-04 — No secrets in source control:** Credentials, API keys, authentication secrets, private partner information, and real student data shall not be committed to the repository.
  - **Acceptance:** `.env` is gitignored, and a `gitleaks` scan of the full history finds no live secret.
- **DR-05 — Data minimization:** The app shall collect and retain only the information needed for its agreed features. Any additional privacy or retention requirements must be confirmed with the partner.
  - **Acceptance:** Every column in `db/schema.sql` maps to a requirement above. Retention rules are confirmed with the partner before any real student data is entered.

## 5. Quality requirements

- **QR-01 — Maintainability:** A teammate should be able to understand the repository structure and reproduce the documented development checks.
  - **Acceptance:** A person outside the team brings the project up from the README alone (success metric M-1).
- **QR-02 — Automated checks:** Pull requests shall run the automated checks available for the current repository state. Checks shall be expanded as application code, build tooling, and automated tests are added.
  - **Acceptance:** `.github/workflows/ci.yml` runs on `pull_request`, and the `tests` check appears on every pull request.
- **QR-03 — Review process:** Changes intended for `main` shall be submitted through a pull request and reviewed by at least one teammate other than the author before merging.
  - **Acceptance:** Branch protection on `main` requires an approving review and blocks direct pushes.
- **QR-04 — Clear failure reporting:** Automated checks shall return a failing status and a useful error message when a required check fails.
  - **Acceptance:** A deliberately broken change, such as a password check that always passes, turns the `tests` check red, and the failing test is named in the log.
- **QR-05 — Mobile direction:** The planned user interface is React Native with Expo, but an installable mobile build is not currently available in this repository.
  - **Acceptance:** The Expo app in `frontend/SkillTrack` starts with the steps in [app_setup.md](./app_setup.md).
- **QR-06 — Industry-standard security:** Until OHSU IT can review the project, the team shall follow OWASP ASVS Level 1, NIST SP 800-63B for passwords, and the OWASP Top 10.
  - **Acceptance:** The Security baseline table in [design.md](./design.md) is updated in each pull request that touches login or student data, and no row marked "Met" is contradicted by the code.

## 6. Constraints

These are limits the team did not choose.

| # | Constraint | Source | Effect on the project |
|---|---|---|---|
| C-1 | OHSU IT has no capacity to review, host, or confirm SSO for this project | OHSU IT, relayed by Kirsten on 2026-12-03 | Hosting and SSO are undecided, and security rules come from industry standards (`R-1`, `R-5`) |
| C-2 | The team may not contact OHSU IT directly | OHSU, through the partner | Every request goes through Kirsten |
| C-3 | The app may not read or write OHSU's other systems | Partner scope | Rosters enter only through a CSV upload |
| C-4 | The skill list comes from the OCNE document the partner sent (NRS 210 skills `001`–`018`, NRS 211 starts at `019`) | Partner | Skill content and IDs follow that document |
| C-5 | Student names, emails, and check-off history are sensitive, and no real patient data may be stored | Partner and privacy rules | DR-01 to DR-05 |
| C-6 | The team will likely hand the app off at the end of the year to a recipient who is not yet named | Partner | Documentation must let a successor run it without us (`R-4`) |
| C-7 | The Week 10 target excludes an installable mobile app | Agreed with Kirsten | The Expo app is a navigation skeleton |
| C-8 | Real-user sessions happen in winter term, and the project ends in spring | Course schedule | Features and security work are sequenced to fit |

## 7. Success metrics

These come from the team's Definition of Shipped, which is kept with the team's documents. Numbers in brackets are set with Kirsten.

| # | Signal that it worked | How it is measured | Collection starts |
|---|---|---|---|
| M-1 | A person outside the team brings SkillTrack up from the README alone and logs in as a seed user in [30] minutes or less | A timed cold run, logged in the handoff document. CI also runs the login integration test against PostgreSQL on every pull request. | CI: when the workflow merges. Cold run: winter term week 6. |
| M-2 | At least [X of Y] instructors or students in a real-user session record a skill check-off without help | Observation sheet per session, plus a SQL count of `ATTEMPT` rows created during the session | The first winter real-user session |
| M-3 | Every OWASP ASVS Level 1 item that applies to the API is marked met, or tied to an owned risk in `risks.md` | The Security baseline table in [design.md](./design.md) | When the table merges |

## 8. Non-goals

- Connecting to, reading, or writing OHSU systems. Rosters come from a CSV.
- An installable mobile build this term.
- Storing any real patient information.
- Skill prerequisite locks. There is no prerequisite table, and students can open any skill.
- A separate admin website. Admins upload rosters inside the same app.
- Single sign-on this term. It waits on OHSU IT.
- Reusing last year's AWS and DynamoDB code.
- Running and supporting the app in production after the handoff.

## 9. Current technical baseline

These are current project facts:

- The frontend is React Native with Expo and TypeScript, in `frontend/SkillTrack`. It is a navigation skeleton and does not call the API yet.
- The data model has 12 tables, documented in [design.md](./design.md) and created by `db/schema.sql`. There is no prerequisite table.
- The API is Python. The only HTTP contract is `POST /login`, specified in [design.md](./design.md). It runs locally and is not deployed.
- The database is PostgreSQL in Docker. Each teammate runs a local container loaded from `db/schema.sql` and `db/seed.sql`.
- Sign-in is email and password for now. The password is stored as an Argon2id hash. SSO waits on OHSU IT.
- CI runs the tests on every pull request against a PostgreSQL service. It does not lint or test the frontend yet.
- An installable mobile build is not in this repository.

## 10. Open questions

The following items must not be treated as settled requirements or implemented assumptions until the team records a decision:

1. Whether OHSU confirms SSO to replace email and password (`R-1`).
2. Who hosts and maintains SkillTrack after the handoff, and when the handoff happens (`R-4`).
3. Whether OHSU reviews the repository or accepts the standards-based self-check (`R-1`, `R-5`).
4. Whether the tentative skill text, required lab hours, student lab hours, and prework columns stay.
5. Whether the normal dosage range stays one text field.
6. QR token rules beyond the columns already in the schema.
7. HTTP calls other than `POST /login`, including how a later call identifies the caller.
8. Linting, a frontend type check, and frontend tests (`R-3`).
9. Additional partner privacy, retention, and deployment constraints.

## 11. Acceptance and verification

A requirement is implemented only when the team can demonstrate it with code and a test that fails if the behavior breaks. Each requirement above states how it is checked. Documentation checks alone do not prove application behavior.

**Tests that exist** (run by `python -m unittest discover -s tests -v`, locally and in CI):

| Test file | What it covers |
|---|---|
| `tests/test_login.py` | Login input validation and password matching, without a database (FR-18) |
| `tests/test_login_api.py` | `POST /login` through the real API handler against PostgreSQL with the seed data: success, case-insensitive email, identical `401` for wrong password and unknown email, `400`, `405`, and `404` (FR-18) |

**Tests still to add** as each feature is built:

- Role and ownership checks for protected operations (FR-01, FR-02).
- Student progress tied to student and skill, not a single course (FR-07).
- Instructor access limited to assigned courses and their rosters (FR-11).
- CSV import validation and clear handling of invalid rows (FR-03, FR-04).
- Drug and case uniqueness (FR-16).
- QR lookup and token validation once the design is finalized (FR-12).

CI is described in [CONTRIBUTING.md](./CONTRIBUTING.md#cicd). The frontend has no automated tests yet (`R-3`).