# SkillTrack Data Design (ER Diagram Guide)

https://app.diagrams.net/#G1D_hitqZ8JL7UlMCYeSGCnbGaE3CYSdzK#%7B%22pageId%22%3A%22NSvE_n2Z1Fs7_2wVULnd%22%7D 

## How to read the diagram

- Each box is one table. The top row is the table name, and the rows below are its columns.
- Each row shows, from left to right: type, column name, key, and a note.
- **PK** (primary key) is the column that identifies one row. In `USER`, email identifies one person.
- **FK** (foreign key) is a column that points to another table's PK. `SKILL_RECORD.userEmail` points to `USER.email`, so a record leads back to its student.
- **UK** is a column whose values must not repeat within the table.
- A line connects two related tables. The end with a bar means "one," and the end with the crow's foot means "zero or more." For example, the line between `USER` and `SKILL_RECORD` means one student has zero or more records.
- "tentative" marks columns we have not decided to keep yet.

## Groups by color

| Group | Tables | Purpose |
| --- | --- | --- |
| People | `USER` | Students, instructors, and admins |
| Skills | `SKILL`, `SKILL_PREREQUISITE` | The skill list and prerequisite skills |
| Practice and check-off | `SKILL_RECORD`, `ATTEMPT`, `QR_CODE` | Each student's records, check-offs, and the QR code used for check-off |
| Courses | `COURSE`, `ENROLLMENT`, `TEACHES`, `COURSE_SKILL` | Enrollment, teaching assignments, and the skills each course requires |
| Drug cards | `DRUG`, `PATIENT_CASE`, `DRUG_CASE` | Drug information and per-patient medication notes |

## The tables

### People: USER

Everyone who uses the app has one row in `USER`. Email is the PK. `role` is Admin, Instructor, or Student, and it decides which screens and permissions the person gets.

An admin registers students in bulk from a CSV with email, name, and current-term courses. The app does not connect to OHSU systems. The CSV is how data gets in.

### Skills: SKILL and SKILL_PREREQUISITE

`SKILL` is the list of skills, shared by everyone. Each row is one skill, with a description, a category, and a rubric.

A skill ID is a number across the whole list, not a number within a course. The skill list is the OCNE document "OCNE Minimum Skill Year 1_Adapted for Monmouth," which our project partner Kristen sent by email. Numbering in the order of that document, the 18 skills in NRS 210 are 001–018, and Client Skin Care, the first new skill in NRS 211, is 019.

Skills do not belong to a course. Students can open and practice skills from courses they are not taking.

`SKILL_PREREQUISITE` means "to open this skill, you must first pass that skill." It works like unlocking skills in a game.

Example: with 017 Medication calculation and 018 Medication administration, one row saying "018 requires 017" keeps 018 locked until the student passes 017.

Prerequisite locks are the team's idea, not a request from the partner. Another option is to open every skill from the start, and we have not decided yet. If `SKILL_PREREQUISITE` has no rows, nothing is ever locked.

### Practice and check-off: SKILL_RECORD, ATTEMPT, QR_CODE

`SKILL_RECORD` is one student's record for one skill. There is one row per student and skill. It does not depend on enrollment, so practice on skills outside the student's courses is recorded too.

`ATTEMPT` is one check-off on a record. It stores who evaluated (`evaluatedBy`), the setting (Clinical, Lecture, or Simulation), the result (pass or retest), and feedback. A skill is passed when this table has a pass row for it.

`QR_CODE` starts a check-off. The student shows the QR code for a skill record, and when the instructor scans it, the app follows this path:

1. The QR token gives the `recordId`
2. The `recordId` gives one `SKILL_RECORD` row
3. That row's `skillId` gives the skill, and its `userEmail` gives the `USER` row, which is the student's profile

Because the skill record holds the student's email as an FK, no separate profile QR code is needed.

### Courses: COURSE, ENROLLMENT, TEACHES, COURSE_SKILL

`COURSE` is the list of courses, such as NRS 210.

`ENROLLMENT` records which students take which courses. One student takes several courses, and one course has many students. This many-to-many relationship does not fit in one column on `USER` or `COURSE`, so it has its own table. With it, instructors can see a student's courses, and students can see their own.

`TEACHES` records which instructors teach which courses. A role of Instructor only says that the person is an instructor. It does not say which courses they teach, so that is stored separately. Instructors are not put in `ENROLLMENT`, so they do not appear on the student roster.

`COURSE_SKILL` records which skills a course requires and whether each is required to pass (`requiredToPass`). Several courses can require the same skill. For example, Pain Assessment (014) is in both NRS 210 and NRS 211. It does not get a new ID for 211. Both courses point to 014.

Progress is not stored on the course tables. When an instructor opens a course, the app builds the view like this:

1. `TEACHES` confirms the instructor teaches the course
2. `ENROLLMENT` lists the course's students
3. `COURSE_SKILL` lists the course's skills
4. For each student and skill, the app looks up `SKILL_RECORD` and reads its `ATTEMPT` rows. No record means not started

A pass belongs to the student and the skill, so a skill passed in 210 also shows as passed in 211.

### Drug cards: DRUG, PATIENT_CASE, DRUG_CASE

This part is based on Marina's document "Drug Card Split into Drug and Cases." See it for the field split and the screen sketches.

Nursing students write down both general information about a drug and information specific to the patients they care for in clinicals. That is why drug cards have two layers.

`DRUG` holds information about the drug itself: generic name, trade names, pronunciation, classes, routes, normal dosage range, IV compatibility, and common side effects. Each student has their own drug cards, with one card per generic name. The IV compatibility field is shown only when IV is one of the routes.

`PATIENT_CASE` tells a student's patients apart. Real patient information cannot be stored, so it holds only a name the student chooses, such as "Clinical Week 3 Pt A." `active` means the student is currently caring for this patient. It is used to filter the drug list to drugs that have an active patient.

`DRUG_CASE` is "this drug for this patient." It holds dose, frequency, route for this patient, onset, peak, duration, mechanism of action, why the patient is getting it, interactions with other medications, lab value changes, patient teaching, assessment before giving it, when to hold it, and evaluation.

One drug is given to many patients, and one patient takes many drugs. So patients are not placed under drugs. `DRUG_CASE` holds each pairing instead. The same drug cannot be added to the same patient twice.

## One term, step by step

### People

| Person | Role | Courses |
| --- | --- | --- |
| Kristen | Instructor | Teaches NRS 210 |
| Alex | Instructor | Teaches NRS 211 |
| Kyohei | Student | 210 |
| Ernest | Student | 210 |
| Marina | Student | 210 and 211 |
| Isaac | Student | 211 |

### 1. Registration at the start of term

When the admin uploads the CSV, these rows are created:

- One `USER` row for each of the six people
- `ENROLLMENT`: Kyohei–210, Ernest–210, Marina–210, Marina–211, Isaac–211
- `TEACHES`: Kristen–210, Alex–211

### 2. Students look at skills

All four students can open every skill in the list.

When they view their own course skills, Kyohei sees 001–018 from 210, and Isaac sees the 211 skills, such as 019 Client Skin Care and 014 Pain Assessment. Each skill also shows whether it is required to pass.

Isaac is not taking 210, but he can practice 002 Handwashing. That practice is saved in Isaac's `SKILL_RECORD`.

### 3. Prerequisites lock skills

This is an example of what happens if we use locks.

- Kyohei has passed 017 Medication calculation, so 018 Medication administration is open
- Ernest has not passed 017 yet, so 018 stays locked. A retest alone keeps it locked

### 4. A check-off with a QR code

1. Kyohei shows the QR code for his Handwashing record
2. Kristen scans it and sees the skill name and Kyohei's profile (name, role, and year)
3. Kristen records the result. `ATTEMPT` gets one row with evaluator Kristen, setting Simulation, result pass, and her comments

### 5. Instructors check progress

When Kristen opens 210, she sees Kyohei, Ernest, and Marina. Isaac is not in 210, so he does not appear.

- Kyohei on 002: passed
- Ernest on 002: no record, so not started

When Alex opens 211, he sees Marina and Isaac.

- Marina on 014 Pain Assessment: she passed it in 210, so it shows as passed in 211 too. She does not need to redo it
- Isaac practiced 002, but 002 is not a 211 skill, so it does not appear here

### 6. A student writes drug cards

1. Kyohei creates a `DRUG` for Acetaminophen (trade name Tylenol, route PO, and so on)
2. With "create new patient and add this drug," he creates "Clinical Week 3 Pt A" and writes the dose, frequency, and reason for this patient
3. Adding another drug to the same patient adds another `DRUG_CASE` row for that patient
4. When his time with the patient ends, he turns off `active`. The drug then no longer appears under the "has an active patient" filter

## Still to decide

- Should we use prerequisite locks, or open every skill from the start?
- Should normal dosage ranges by age, weight, gender, and pregnancy be split into their own table?
- Should trade names and routes be their own tables instead of text?
- Should students be able to reorder the per-patient fields?
- Study mode, which hides fields so students can memorize them, is a screen feature, so no table was added
- Should the term be part of what identifies a course? Right now one course code is one row
- Should the "tentative" columns (lab hours, prework, steps, and so on) stay?
