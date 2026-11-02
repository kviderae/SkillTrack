# SkillTrack Requirements

**Status:** Baseline for team review. Confirm requirements with the team and partner before treating proposed behavior as final.  
**Related design:** [System design and logical data model](./design.md).  
**Decision records:** [RFCs](./rfcs/).

## 1. Purpose and scope

SkillTrack is a planned educational portfolio app for OHSU nursing students. Students use it to track clinical skill practice and check-offs and to organize drug cards. Instructors review progress in courses they teach and record check-off outcomes. An administrator imports people and course enrollments from a CSV file.

The project does **not** connect to OHSU systems. The current repository contains planning documentation, not a runnable application. The architecture and implementation details described in proposed RFCs are not final decisions.

## 2. User roles

- **Student:** views the skill catalog, tracks their own progress, and manages their drug cards and student-created case labels.
- **Instructor:** reviews progress for courses they teach and records check-off outcomes and feedback.
- **Administrator:** imports user and enrollment information from an approved CSV file.

## 3. Functional requirements

### Accounts and permissions

- **FR-01 — Role-aware access:** The application shall distinguish Student, Instructor, and Admin roles and limit views and actions according to the authenticated user's role.
- **FR-02 — Protected user data:** A user shall not be able to access or change another user's private data unless their role and assigned responsibilities permit it.
- **FR-03 — Account provisioning:** An administrator shall be able to import user and enrollment data from a CSV. The app shall not create or modify records in OHSU systems.
- **FR-04 — Validate imports:** The import process shall validate required fields and report invalid rows rather than silently treating malformed input as valid data.

### Skills and student progress

- **FR-05 — Shared skill catalog:** Students shall be able to browse a shared catalog of skills, including each skill's description, category, and rubric where provided.
- **FR-06 — Practice outside enrolled courses:** A student shall be able to view and practice a catalog skill even when the skill is not required by one of their current courses.
- **FR-07 — One record per student and skill:** Progress shall be associated with a student and a skill, not solely with a course enrollment. A student's pass for a skill shall be visible anywhere that same skill is required.
- **FR-08 — Check-off history:** The system shall record check-off attempts, including the evaluator, setting, result (pass or in progress), and feedback when supplied.
- **FR-09 — Progress status:** The student and authorized instructors shall be able to distinguish a skill that has not been started from one with recorded attempts, and one that has been passed.
                                    - **FR-10 — Course skill requirements:** A course view shall identify the skills associated with that course and whether each skill is required to pass.
- **FR-11 — Instructor course scope:** An instructor shall see progress for students enrolled in courses they teach, not unrelated course rosters.
- **FR-12 — QR-assisted check-off:** The intended workflow allows a student to present a QR code for a skill record and an instructor to use it to find the corresponding student and skill record. Token format, expiration, and scan implementation require a technical decision before implementation.

### Drug cards

- **FR-13 — Drug information:** A student shall be able to organize general information about a drug, such as generic name, trade names, pronunciation, classes, routes, dosage range, IV compatibility, and common side effects where those fields are finalized.
- **FR-14 — Student-created case labels:** A student shall be able to create a label to distinguish a clinical case, such as "Clinical Week 3 Pt A."
- **FR-15 — Case-specific notes:** A student shall be able to associate drug information with a case, including dose, frequency, route, reason for use, interactions, relevant lab changes, patient teaching, assessment, hold criteria, and evaluation when those fields are finalized.
- **FR-16 — Avoid duplicate pairings:** The same drug shall not be added to the same student-created case more than once.
- **FR-17 — Active case filter:** A student shall be able to mark a case active or inactive and filter drug cards by whether their associated case is active.

## 4. Data and privacy requirements

- **DR-01 — No real patient data:** A case shall contain only a student-created label. The app and development fixtures shall not store real patient names, identifiers, or other identifiable patient information.
- **DR-02 — Protect student information:** Names, email addresses, roles, enrollments, and check-off history shall be treated as sensitive student information and protected from unauthorized access.
- **DR-03 — Synthetic test data:** Sample data, automated tests, screenshots, and demonstrations shall use made-up people and non-sensitive example data.
- **DR-04 — No secrets in source control:** Credentials, API keys, authentication secrets, private partner information, and real student data shall not be committed to the repository.
- **DR-05 — Data minimization:** The app shall collect and retain only the information needed for its agreed features. Any additional privacy or retention requirements must be confirmed with the partner.

## 5. Quality requirements

- **QR-01 — Maintainability:** A teammate should be able to understand the repository structure and reproduce the documented development checks.
- **QR-02 — Automated checks:** Pull requests shall run the automated checks available for the current repository state. Checks shall be expanded as application code, build tooling, and automated tests are added.
- **QR-03 — Review process:** Changes intended for `main` shall be submitted through a pull request and reviewed by at least one teammate other than the author before merging.
- **QR-04 — Clear failure reporting:** Automated checks shall return a failing status and a useful error message when a required check fails.
- **QR-05 — Mobile direction:** The planned user interface is React Native with Expo, but an installable mobile build is not currently available in this repository.

## 6. Current technical baseline

These are current project facts, not claims that the implementation already exists:

- The intended frontend direction is React Native with Expo and JavaScript/JSX.
- The agreed logical model has 13 entities documented in [design.md](./design.md).
- API Gateway and Lambda are the intended request path, but the API is not deployed and no HTTP contract has been specified.
- DynamoDB is the agreed database service, but the table/key mapping remains proposed and no tables for this model have been created.
- Cognito is being considered for authentication, but the identity provider and authorization implementation have not been finalized.
- The application scaffold, local run commands, linting tools, test framework, and installable build are not present yet.

## 7. Explicitly undecided

The following items must not be treated as settled requirements or implemented assumptions until the team records a decision:

1. Physical DynamoDB table layout, primary keys, indexes, and access patterns.
2. Final identity provider and authentication configuration (waitinng on OHSU).
3. Whether skills can be locked behind prerequisites.
4. Final drug-card fields and whether some fields become separate entities.
5. QR token structure, expiration, and security controls.
6. The HTTP API contract, including endpoints, request/response schemas, and error responses.
7. Final app scaffold, dependencies, local setup, linting, test framework, and build commands.
8. Additional partner privacy, hosting, retention, and deployment constraints.

## 8. Acceptance and verification

Requirements are considered implemented only when the team can demonstrate them through code and appropriate tests. Documentation-only checks do not prove application behavior.

As the application is built, add automated tests for at least:

- Role and ownership checks for protected operations.
- Student progress being tied to student + skill rather than a single course.
- Instructor access being limited to assigned courses and their rosters.
- CSV import validation and clear handling of invalid rows.
- Drug/case uniqueness and protection.
- QR lookup and token validation once the design is finalized.



For this initial documentation-only baseline, CI checks that required project documentation exists and contains the key scope, privacy, and undecided-status sections. It does **not** claim to build or test a mobile app or backend that is not yet in the repository.
