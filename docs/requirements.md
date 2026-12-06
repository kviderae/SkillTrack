# SkillTrack Requirements

**Status:** Baseline for team review. Confirm requirements with the team and partner before treating proposed behavior as final.  
**Related design:** [System design and logical data model](./design.md).  
**Decision records:** [RFCs](./rfcs/).

## 1. Purpose and scope

SkillTrack is a planned educational portfolio app for OHSU nursing students. Students use it to track clinical skill practice and check-offs and to organize drug cards. Instructors review progress in courses they teach and record check-off outcomes. An administrator imports people and course enrollments from a CSV file.

The project does **not** read or write OHSU's other systems. Development uses a shared local Docker setup. The app is hosted on OHSU's servers only after this repository passes their security review. The architecture and implementation details described in proposed RFCs are not final decisions.

## 2. User roles

- **Student:** views the skill catalog, tracks their own progress, and manages their drug cards and student-created case labels.
- **Instructor:** reviews progress for courses they teach and records check-off outcomes and feedback.
- **Administrator:** imports user and enrollment information from an approved CSV file.

## 3. Functional requirements

### Accounts and permissions

- **FR-01 — Role-aware access:** The application shall distinguish Student, Instructor, and Admin roles and limit views and actions according to the authenticated user's role.
  - **Acceptance criteria:**
    - An authenticated user can access views and actions permitted for their assigned role.
    - Attempts to perform actions outside the user's assigned permissions are rejected, including requests made directly to the API.

- **FR-02 — Protected user data:** A user shall not be able to access or change another user's private data unless their role and assigned responsibilities permit it.
  - **Acceptance criteria:**
    - Students can access and manage their own private records.
    - Access to another user's private records is rejected unless explicitly permitted by the user's role and assigned responsibilities.

- **FR-03 — Account provisioning:** An administrator shall be able to import user and enrollment data from a CSV. The app shall not create or modify records in OHSU systems.
  - **Acceptance criteria:**
    - An administrator can import valid user and enrollment records using the approved CSV format.
    - Users without administrator permissions cannot perform the import.
    - Imported records are stored within SkillTrack without modifying external OHSU systems.

- **FR-04 — Validate imports:** The import process shall validate required fields and report invalid rows rather than silently treating malformed input as valid data.
  - **Acceptance criteria:**
    - Rows containing missing required fields or invalid values are identified.
    - Invalid rows are reported with sufficient information for the administrator to identify the affected rows.
    - Invalid rows are not silently accepted as valid records.
      
### Skills and student progress

- **FR-05 — Shared skill catalog:** Students shall be able to browse a shared catalog of skills, including each skill's description, category, and rubric where provided.
  - **Acceptance criteria:**
    - Students can view the skills available in the shared catalog.
    - Each skill displays its description, category, and rubric when those values are available.

- **FR-06 — Practice outside enrolled courses:** A student shall be able to view and practice a catalog skill even when the skill is not required by one of their current courses.
  - **Acceptance criteria:**
    - Students can access catalog skills independently of their course enrollments.
    - A skill is not excluded from practice solely because it is not associated with a student's current courses.

- **FR-07 — One record per student and skill:** Progress shall be associated with a student and a skill, not solely with a course enrollment. A student's pass for a skill shall be visible anywhere that same skill is required.
  - **Acceptance criteria:**
    - A student has no more than one logical progress record for the same skill.
    - When a student passes a skill required by multiple courses, the passed status is reflected in each applicable course.
    - Check-off attempts for the same student and skill remain associated with that student's skill history.

- **FR-08 — Check-off history:** The system shall record check-off attempts, including the evaluator, setting, result (pass or retest), and feedback when supplied. No attempt means no row.
  - **Acceptance criteria:**
    - Each recorded check-off attempt includes the evaluator, setting, and result.
    - Feedback is retained when supplied.
    - Multiple attempts remain available as part of the student's check-off history.
    - No check-off attempt row exists for a skill that has never been attempted.

- **FR-09 — Progress status:** The student and authorized instructors shall be able to distinguish a skill that has not been started from one with recorded attempts, and one that has been passed.
  - **Acceptance criteria:**
    - A skill with no recorded attempts is distinguishable from a skill with recorded attempts.
    - A skill with recorded attempts but no passing result is distinguishable from a passed skill.
    - Students and authorized instructors can view the applicable progress status.

- **FR-10 — Course skill requirements:** A course view shall identify the skills associated with that course and whether each skill is required to pass.
  - **Acceptance criteria:**
    - A course view displays the skills associated with that course.
    - Skills required to pass are distinguishable from skills that are not required.

- **FR-11 — Instructor course scope:** An instructor shall see progress for students enrolled in courses they teach, not unrelated course rosters.
  - **Acceptance criteria:**
    - An instructor can access the roster and applicable student progress for courses they teach.
    - An instructor cannot access unrelated course rosters or student progress through unauthorized requests.

- **FR-12 — QR-assisted check-off:** The intended workflow allows a student to present a QR code for a skill record and an instructor to use it to find the corresponding student and skill record. Token format, expiration, and scan implementation require a technical decision before implementation.
  - **Proposed acceptance criteria:**
    - A student can present a QR code associated with the intended student and skill record.
    - An authorized instructor can use a valid QR code to locate the corresponding record.
    - Invalid QR codes do not provide access to protected records.
    - Additional token validation and expiration criteria will be defined once the technical decision is finalized.
      
### Drug cards

- **FR-13 — Drug information:** A student shall be able to organize general information about a drug, such as generic name, trade names, pronunciation, classes, routes, dosage range, IV compatibility, and common side effects where those fields are finalized.
  - **Acceptance criteria:**
    - A student can enter and retrieve general drug information using the agreed fields.
    - Saved drug information remains associated with the corresponding drug record.
    - Field-specific validation criteria will be finalized when the drug information fields are agreed upon.

- **FR-14 — Student-created case labels:** A student shall be able to create a label to distinguish a clinical case, such as "Clinical Week 3 Pt A."
  - **Acceptance criteria:**
    - A student can create a case using a student-defined label.
    - The saved case label is available when organizing the student's drug information.
    - Case labels must not contain identifiable patient information.

- **FR-15 — Case-specific notes:** A student shall be able to associate drug information with a case, including dose, frequency, route, reason for use, interactions, relevant lab changes, patient teaching, assessment, hold criteria, and evaluation when those fields are finalized.
  - **Acceptance criteria:**
    - A student can associate a drug with a student-created case.
    - Case-specific information is saved and can be retrieved for the corresponding drug and case.
    - Notes associated with one case remain separate from notes associated with another case.
    - Field-specific validation criteria will be finalized when the case-specific fields are agreed upon.

- **FR-16 — Avoid duplicate pairings:** The same drug shall not be added to the same student-created case more than once.
  - **Acceptance criteria:**
    - A drug can be associated with a student-created case once.
    - An attempt to add the same drug to the same case again does not create a duplicate association.
    - The same drug can be associated with different cases.

- **FR-17 — Active case filter:** A student shall be able to mark a case active or inactive and filter drug cards by whether their associated case is active.
  - **Acceptance criteria:**
    - A student can change a case between active and inactive states.
    - The active-case filter displays drug cards associated with active cases.
    - Inactive cases are excluded when the active-case filter is applied.

## 4. Data and privacy requirements

- **DR-01 — No real patient data:** A case shall contain only a student-created label. The app and development fixtures shall not store real patient names, identifiers, or other identifiable patient information.
  - **Verification criteria:** The case data model does not require real patient identifiers, and development fixtures and demonstrations are reviewed to confirm that they contain no identifiable patient information.

- **DR-02 — Protect student information:** Names, email addresses, roles, enrollments, and check-off history shall be treated as sensitive student information and protected from unauthorized access.
  - **Verification criteria:** Access-control tests demonstrate that unauthorized users cannot retrieve or modify protected student information.

- **DR-03 — Synthetic test data:** Sample data, automated tests, screenshots, and demonstrations shall use made-up people and non-sensitive example data.
  - **Verification criteria:** Test fixtures, sample data, screenshots, and demonstration records are reviewed to confirm that they use synthetic, non-sensitive information.

- **DR-04 — No secrets in source control:** Credentials, API keys, authentication secrets, private partner information, and real student data shall not be committed to the repository.
  - **Verification criteria:** Repository history is checked for exposed credentials and sensitive information. Any identified live credentials are revoked or rotated, and corrective actions are documented.

- **DR-05 — Data minimization:** The app shall collect and retain only the information needed for its agreed features. Any additional privacy or retention requirements must be confirmed with the partner.
  - **Verification criteria:** Stored data fields can be associated with an agreed feature or operational requirement. Additional data collection and retention requirements remain subject to partner confirmation.

## 5. Quality requirements

- **QR-01 — Maintainability:** A teammate should be able to understand the repository structure and reproduce the documented development checks.
  - **Acceptance criteria:** A teammate can follow the documented instructions from a clean repository clone and reproduce the documented setup and development checks without requiring undocumented steps.

- **QR-02 — Automated checks:** Pull requests shall run the automated checks available for the current repository state. Checks shall be expanded as application code, build tooling, and automated tests are added.
  - **Acceptance criteria:** Automated checks run on every pull request. At least one application test fails when the behavior it covers is deliberately broken.

- **QR-03 — Review process:** Changes intended for `main` shall be submitted through a pull request and reviewed by at least one teammate other than the author before merging.
  - **Acceptance criteria:** Changes merged into `main` have an associated pull request and a recorded review by a teammate other than the author.

- **QR-04 — Clear failure reporting:** Automated checks shall return a failing status and a useful error message when a required check fails.
  - **Acceptance criteria:** A deliberately failing check produces a failed CI status and output that identifies the failed check.
- **QR-05 — Mobile direction:** The planned user interface is React Native with Expo, but an installable mobile build is not currently available in this repository.
  - **Acceptance criteria:** The frontend is developed using React Native with Expo and can be launched in a supported mobile development environment by following the documented setup instructions. Once an installable build is available, it can be installed and launched on a supported mobile device.
 
## 6. Constraints

The following constraints define the external limits within which SkillTrack is developed and operated.

- **C-01 — Project timeline:** Development and required project milestones must follow the academic capstone schedule.
- **C-02 — Hosting and security approval:** SkillTrack may be hosted on OHSU servers only after the repository passes OHSU's required security review.
- **C-03 — Institutional system boundaries:** SkillTrack must not directly read from, write to, or modify records in other OHSU systems.
- **C-04 — Patient privacy:** SkillTrack must not collect or store real patient names, identifiers, or other identifiable patient information.
- **C-05 — Student information protection:** Student information must be protected from unauthorized access. Additional institutional privacy and retention requirements are subject to partner confirmation.
- **C-06 — Development data:** Development fixtures, automated tests, screenshots, and demonstrations must use synthetic, non-sensitive data.
- **C-07 — Institutional authentication dependency:** The implementation and availability of OHSU single sign-on depend on coordination with OHSU IT. Until the necessary information is provided, SSO requirements remain undecided.

Additional partner-imposed constraints concerning privacy, retention, hosting, and deployment will be documented as they are confirmed.

## 7. Current technical baseline

These are current project facts:

- The intended frontend direction is React Native with Expo and JavaScript/JSX.
- The data model has 12 tables, documented in [design.md](./design.md) and created by `db/schema.sql`. There is no prerequisite table.
- The API is Python. The only HTTP contract is `POST /login`, specified in [design.md](./design.md). It runs locally and is not deployed.
- The database is PostgreSQL in local Docker. `db/schema.sql` is the schema. The team shares that database while developing.
- Sign-in is email and password for now. The password is stored as an Argon2id hash. SSO waits on OHSU IT.
- An installable mobile build is not in this repository.

## 8. Non-goals

SkillTrack is intended to support nursing education through clinical skill tracking, check-off records, and drug card organization. The following are outside the intended scope of the project.

- **NG-01 — Electronic health records:** SkillTrack is not intended to function as an electronic health record or patient management system.
- **NG-02 — Patient information management:** SkillTrack will not collect, store, or manage identifiable patient records. Student-created case labels are used only to organize educational information.
- **NG-03 — Institutional system integration:** SkillTrack will not directly read from, write to, or modify records in other OHSU systems, apart from any separately approved authentication integration.
- **NG-04 — Institutional account management:** SkillTrack will not create or modify accounts or enrollment records within OHSU's existing systems. CSV imports provision records within SkillTrack only.

## 9. Explicitly undecided

The following items must not be treated as settled requirements or implemented assumptions until the team records a decision:

1. When SSO replaces email and password. OHSU IT has not answered.
2. Whether the tentative skill text, required lab hours, student lab hours, and prework columns stay.
3. Whether the normal dosage range stays one text field.
4. QR token rules beyond the columns already in the schema.
5. HTTP calls other than `POST /login`, including how a later call identifies the caller.
6. Final app scaffold, dependencies, local setup, linting, test framework, and build commands.
7. Additional partner privacy, hosting, retention, and deployment constraints.

## 10. Acceptance and verification

Requirements are considered implemented only when the team can demonstrate them through code and appropriate tests. Documentation-only checks do not prove application behavior.

As the application is built, add automated tests for at least:

- Role and ownership checks for protected operations.
- Student progress being tied to student + skill rather than a single course.
- Instructor access being limited to assigned courses and their rosters.
- CSV import validation and clear handling of invalid rows.
- Drug/case uniqueness and protection.
- QR lookup and token validation once the design is finalized.



For this initial documentation-only baseline, CI checks that required project documentation exists and contains the key scope, privacy, and undecided-status sections. It does **not** claim to build or test a mobile app or backend that is not yet in the repository.
