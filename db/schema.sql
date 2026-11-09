CREATE TABLE app_user (
    email text PRIMARY KEY CHECK (email = lower(email) AND email LIKE '%_@_%'),
    first_name text,
    last_name text,
    role text NOT NULL CHECK (role IN ('Admin', 'Instructor', 'Student')),
    year integer
);

COMMENT ON TABLE app_user IS 'USER entity from the ER diagram.';
COMMENT ON COLUMN app_user.year IS 'tentative';

CREATE TABLE course (
    course_id text PRIMARY KEY,
    course_code text NOT NULL UNIQUE,
    name text,
    short_description text
);

CREATE TABLE skill (
    skill_id text PRIMARY KEY,
    name text NOT NULL UNIQUE,
    description text,
    category text,
    steps text,
    rubric text,
    required_lab_hours numeric CHECK (required_lab_hours IS NULL OR required_lab_hours >= 0)
);

COMMENT ON COLUMN skill.steps IS 'tentative';
COMMENT ON COLUMN skill.rubric IS 'tentative';
COMMENT ON COLUMN skill.required_lab_hours IS 'tentative';

CREATE TABLE skill_prerequisite (
    skill_id text NOT NULL REFERENCES skill (skill_id),
    prerequisite_skill_id text NOT NULL REFERENCES skill (skill_id),
    PRIMARY KEY (skill_id, prerequisite_skill_id),
    CHECK (skill_id <> prerequisite_skill_id)
);

COMMENT ON COLUMN skill_prerequisite.prerequisite_skill_id IS 'tentative';

CREATE TABLE enrollment (
    user_email text NOT NULL REFERENCES app_user (email),
    course_id text NOT NULL REFERENCES course (course_id),
    PRIMARY KEY (user_email, course_id)
);

CREATE TABLE teaches (
    user_email text NOT NULL REFERENCES app_user (email),
    course_id text NOT NULL REFERENCES course (course_id),
    PRIMARY KEY (user_email, course_id)
);

CREATE TABLE course_skill (
    course_id text NOT NULL REFERENCES course (course_id),
    skill_id text NOT NULL REFERENCES skill (skill_id),
    required_to_pass boolean NOT NULL,
    PRIMARY KEY (course_id, skill_id)
);

CREATE TABLE skill_record (
    record_id text PRIMARY KEY,
    user_email text NOT NULL REFERENCES app_user (email),
    skill_id text NOT NULL REFERENCES skill (skill_id),
    lab_hours numeric CHECK (lab_hours IS NULL OR lab_hours >= 0),
    prework_complete boolean,
    UNIQUE (user_email, skill_id)
);

COMMENT ON COLUMN skill_record.lab_hours IS 'tentative';
COMMENT ON COLUMN skill_record.prework_complete IS 'tentative';

CREATE TABLE attempt (
    attempt_id text PRIMARY KEY,
    record_id text NOT NULL REFERENCES skill_record (record_id),
    attempt_number integer NOT NULL CHECK (attempt_number > 0),
    result text NOT NULL CHECK (result IN ('pass', 'retest')),
    feedback text,
    attempted_at timestamptz NOT NULL,
    evaluated_by text NOT NULL REFERENCES app_user (email),
    evaluator_role text CHECK (evaluator_role IN ('Clinical', 'Lecture', 'Simulation')),
    UNIQUE (record_id, attempt_number)
);

CREATE TABLE qr_code (
    token text PRIMARY KEY,
    record_id text NOT NULL REFERENCES skill_record (record_id),
    expires_at timestamptz NOT NULL
);

CREATE TABLE drug (
    drug_id text PRIMARY KEY,
    user_email text NOT NULL REFERENCES app_user (email),
    generic_name text NOT NULL,
    trade_names text,
    pronunciation text,
    pharmacologic_class text,
    therapeutic_class text,
    routes text,
    normal_dosage_range text,
    iv_compatibility text,
    common_side_effects text,
    UNIQUE (user_email, generic_name)
);

CREATE TABLE patient_case (
    case_id text PRIMARY KEY,
    user_email text NOT NULL REFERENCES app_user (email),
    case_name text,
    active boolean NOT NULL DEFAULT false
);

CREATE TABLE drug_case (
    drug_case_id text PRIMARY KEY,
    drug_id text NOT NULL REFERENCES drug (drug_id),
    case_id text NOT NULL REFERENCES patient_case (case_id),
    dose text,
    time_frequency text,
    route text,
    onset text,
    peak text,
    duration text,
    nursing_implications text,
    mechanism_of_action text,
    why_patient_getting_med text,
    interactions text,
    lab_value_alterations text,
    patient_teaching text,
    nursing_assessment text,
    hold_assessment text,
    evaluation text,
    UNIQUE (drug_id, case_id)
);

-- PostgreSQL does not index foreign keys. These cover lookups the primary key does not.
CREATE INDEX skill_record_skill_id_idx ON skill_record (skill_id);
CREATE INDEX attempt_record_id_idx ON attempt (record_id);
CREATE INDEX attempt_evaluated_by_idx ON attempt (evaluated_by);
CREATE INDEX qr_code_record_id_idx ON qr_code (record_id);
CREATE INDEX enrollment_course_id_idx ON enrollment (course_id);
CREATE INDEX teaches_course_id_idx ON teaches (course_id);
CREATE INDEX course_skill_skill_id_idx ON course_skill (skill_id);
CREATE INDEX skill_prerequisite_prerequisite_skill_id_idx ON skill_prerequisite (prerequisite_skill_id);
CREATE INDEX patient_case_user_email_idx ON patient_case (user_email);
CREATE INDEX drug_case_case_id_idx ON drug_case (case_id);
