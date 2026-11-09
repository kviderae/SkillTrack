BEGIN;

TRUNCATE
    app_user,
    course,
    skill
RESTART IDENTITY CASCADE;

INSERT INTO app_user (email, first_name, last_name, role, year) VALUES
    ('kirsten.instructor@example.com', 'Kirsten', NULL, 'Instructor', NULL),
    ('alex.instructor@example.com', 'Alex', NULL, 'Instructor', NULL),
    ('kyohei.student@example.com', 'Kyohei', NULL, 'Student', 1),
    ('ernest.student@example.com', 'Ernest', NULL, 'Student', 1),
    ('marina.student@example.com', 'Marina', NULL, 'Student', 1),
    ('isaac.student@example.com', 'Isaac', NULL, 'Student', 1);

INSERT INTO course (course_id, course_code, name, short_description) VALUES
    ('NRS210', 'NRS210', 'NRS 210', NULL),
    ('NRS211', 'NRS211', 'NRS 211', NULL);

INSERT INTO skill (skill_id, name, description, category, steps, rubric, required_lab_hours) VALUES
    ('001', 'Principles of Infection control & PPE', NULL, NULL, NULL, NULL, NULL),
    ('002', 'Handwashing', NULL, NULL, NULL, NULL, NULL),
    ('003', 'Isolation technique', NULL, NULL, NULL, NULL, NULL),
    ('004', 'Body mechanics', NULL, NULL, NULL, NULL, NULL),
    ('005', 'Client/environment safety, bed making', NULL, NULL, NULL, NULL, NULL),
    ('006', 'Vital signs & SpO2 (pulse oximetry)', NULL, NULL, NULL, NULL, NULL),
    ('007', 'Height & Weight', NULL, NULL, NULL, NULL, NULL),
    ('008', 'Health History interviewing (across the lifespan)', NULL, NULL, NULL, NULL, NULL),
    ('009', 'Client hygiene', NULL, NULL, NULL, NULL, NULL),
    ('010', 'Safe patient handling: positioning, transfers & mobilizing', NULL, NULL, NULL, NULL, NULL),
    ('011', 'Client range of motion', NULL, NULL, NULL, NULL, NULL),
    ('012', 'Client’s ADLs, mobility, fall risk', NULL, NULL, NULL, NULL, NULL),
    ('013', 'Nutrition and elimination procedures, I&O', NULL, NULL, NULL, NULL, NULL),
    ('014', 'Pain Assessment & Management: Acute & Chronic', NULL, NULL, NULL, NULL, NULL),
    ('015', 'Nursing Documentation', NULL, NULL, NULL, NULL, NULL),
    ('016', 'Introduction to Syringes and Needles (added as relevant to DC360 module)', NULL, NULL, NULL, NULL, NULL),
    ('017', 'Medication calculation', NULL, NULL, NULL, NULL, NULL),
    ('018', 'Medication administration: Topical (skin, ear, eye, rectal), Oral, Inhaled', NULL, NULL, NULL, NULL, NULL),
    ('019', 'Client Skin Care & Pressure Ulcer Prevention', NULL, NULL, NULL, NULL, NULL);

-- Example lock from the walkthrough. The team has not decided to keep locks.
INSERT INTO skill_prerequisite (skill_id, prerequisite_skill_id) VALUES
    ('018', '017');

INSERT INTO enrollment (user_email, course_id) VALUES
    ('kyohei.student@example.com', 'NRS210'),
    ('ernest.student@example.com', 'NRS210'),
    ('marina.student@example.com', 'NRS210'),
    ('marina.student@example.com', 'NRS211'),
    ('isaac.student@example.com', 'NRS211');

INSERT INTO teaches (user_email, course_id) VALUES
    ('kirsten.instructor@example.com', 'NRS210'),
    ('alex.instructor@example.com', 'NRS211');

-- The walkthrough says each course skill shows required_to_pass. It does not say which are required.
-- These sample rows set the flag to true.
INSERT INTO course_skill (course_id, skill_id, required_to_pass) VALUES
    ('NRS210', '001', true),
    ('NRS210', '002', true),
    ('NRS210', '003', true),
    ('NRS210', '004', true),
    ('NRS210', '005', true),
    ('NRS210', '006', true),
    ('NRS210', '007', true),
    ('NRS210', '008', true),
    ('NRS210', '009', true),
    ('NRS210', '010', true),
    ('NRS210', '011', true),
    ('NRS210', '012', true),
    ('NRS210', '013', true),
    ('NRS210', '014', true),
    ('NRS210', '015', true),
    ('NRS210', '016', true),
    ('NRS210', '017', true),
    ('NRS210', '018', true),
    ('NRS211', '014', true),
    ('NRS211', '019', true);

INSERT INTO skill_record (record_id, user_email, skill_id, lab_hours, prework_complete) VALUES
    ('rec-kyohei-002', 'kyohei.student@example.com', '002', 1.0, true),
    ('rec-kyohei-017', 'kyohei.student@example.com', '017', NULL, NULL),
    ('rec-ernest-017', 'ernest.student@example.com', '017', NULL, NULL),
    ('rec-marina-014', 'marina.student@example.com', '014', NULL, NULL),
    ('rec-isaac-002', 'isaac.student@example.com', '002', NULL, NULL);

-- Handwashing is the check-off the walkthrough describes.
-- 017 and 014 are passes the same section uses. Ernest's 017 is a retest, so 018 stays locked.
-- evaluator_role is the diagram column. The walkthrough calls that value the setting.
INSERT INTO attempt (
    attempt_id, record_id, attempt_number, result, feedback, attempted_at, evaluated_by, evaluator_role
) VALUES
    (
        'att-kyohei-002', 'rec-kyohei-002', 1, 'pass',
        'Passed handwashing.', '2026-11-01T15:00:00Z',
        'kirsten.instructor@example.com', 'Simulation'
    ),
    (
        'att-kyohei-017', 'rec-kyohei-017', 1, 'pass',
        NULL, '2026-10-20T15:00:00Z',
        'kirsten.instructor@example.com', NULL
    ),
    (
        'att-ernest-017', 'rec-ernest-017', 1, 'retest',
        NULL, '2026-10-20T16:00:00Z',
        'kirsten.instructor@example.com', NULL
    ),
    (
        'att-marina-014', 'rec-marina-014', 1, 'pass',
        NULL, '2026-10-15T15:00:00Z',
        'kirsten.instructor@example.com', NULL
    );

INSERT INTO qr_code (token, record_id, expires_at) VALUES
    ('sample-token-kyohei-002', 'rec-kyohei-002', '2026-12-01T00:00:00Z');

INSERT INTO drug (
    drug_id, user_email, generic_name, trade_names, pronunciation,
    pharmacologic_class, therapeutic_class, routes, normal_dosage_range,
    iv_compatibility, common_side_effects
) VALUES (
    'drug-kyohei-acetaminophen', 'kyohei.student@example.com', 'Acetaminophen',
    'Tylenol', NULL, NULL, NULL, 'PO', NULL, NULL, NULL
);

-- active is off, as at the end of the walkthrough.
INSERT INTO patient_case (case_id, user_email, case_name, active) VALUES
    ('case-kyohei-week3-a', 'kyohei.student@example.com', 'Clinical Week 3 Pt A', false);

INSERT INTO drug_case (
    drug_case_id, drug_id, case_id, dose, time_frequency, route, onset, peak, duration,
    nursing_implications, mechanism_of_action, why_patient_getting_med, interactions,
    lab_value_alterations, patient_teaching, nursing_assessment, hold_assessment, evaluation
) VALUES (
    'dc-kyohei-acetaminophen-week3',
    'drug-kyohei-acetaminophen',
    'case-kyohei-week3-a',
    'sample dose',
    'sample frequency',
    NULL, NULL, NULL, NULL, NULL, NULL,
    'sample reason',
    NULL, NULL, NULL, NULL, NULL, NULL
);

COMMIT;
