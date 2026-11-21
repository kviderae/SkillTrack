CREATE TABLE app_user (
    user_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    email text NOT NULL UNIQUE CHECK (email = lower(email) AND email LIKE '%_@_%'),
    password_hash text,
    external_subject text UNIQUE,
    first_name text,
    last_name text,
    role text NOT NULL CHECK (role IN ('Admin', 'Instructor', 'Student'))
);

COMMENT ON COLUMN app_user.password_hash IS 'Argon2id hash of the password, not the typed password. Empty when unused.';
COMMENT ON COLUMN app_user.external_subject IS 'SSO subject. Empty until SSO is chosen.';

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

CREATE TABLE enrollment (
    user_id uuid NOT NULL REFERENCES app_user (user_id),
    course_id text NOT NULL REFERENCES course (course_id),
    term text NOT NULL CHECK (term IN ('Spring', 'Summer', 'Winter', 'Fall')),
    year integer NOT NULL CHECK (year >= 2000),
    PRIMARY KEY (user_id, course_id, term, year)
);

CREATE TABLE teaches (
    user_id uuid NOT NULL REFERENCES app_user (user_id),
    course_id text NOT NULL REFERENCES course (course_id),
    PRIMARY KEY (user_id, course_id)
);

CREATE TABLE course_skill (
    course_id text NOT NULL REFERENCES course (course_id),
    skill_id text NOT NULL REFERENCES skill (skill_id),
    required_to_pass boolean NOT NULL,
    PRIMARY KEY (course_id, skill_id)
);

CREATE TABLE skill_record (
    record_id text PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES app_user (user_id),
    skill_id text NOT NULL REFERENCES skill (skill_id),
    lab_hours numeric CHECK (lab_hours IS NULL OR lab_hours >= 0),
    prework_complete boolean,
    UNIQUE (user_id, skill_id)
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
    evaluated_by uuid NOT NULL REFERENCES app_user (user_id),
    setting text NOT NULL CHECK (setting IN ('Clinical', 'Skills lab', 'Simulation')),
    UNIQUE (record_id, attempt_number)
);

CREATE TABLE qr_code (
    token text PRIMARY KEY,
    record_id text NOT NULL REFERENCES skill_record (record_id),
    expires_at timestamptz NOT NULL
);

CREATE TABLE drug (
    drug_id text PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES app_user (user_id),
    generic_name text NOT NULL,
    trade_names text,
    pronunciation text,
    pharmacologic_class text,
    therapeutic_class text,
    routes text,
    normal_dosage_range text,
    iv_compatibility text,
    common_side_effects text,
    UNIQUE (user_id, generic_name)
);

CREATE TABLE patient_case (
    case_id text PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES app_user (user_id),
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
CREATE INDEX patient_case_user_id_idx ON patient_case (user_id);
CREATE INDEX drug_case_case_id_idx ON drug_case (case_id);
