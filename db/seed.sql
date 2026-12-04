BEGIN;

TRUNCATE
    app_user,
    course,
    skill
RESTART IDENTITY CASCADE;

-- Local seed only. Every example.com user signs in with skilltrack-seed.
-- The value below is an Argon2id hash of that password, not the password itself.
INSERT INTO app_user (user_id, email, first_name, last_name, role, password_hash) VALUES
    ('00000000-0000-4000-8000-000000000001', 'kirsten.instructor@example.com', 'Kirsten', NULL, 'Instructor', '$argon2id$v=19$m=65536,t=3,p=4$hFrAuw7peeQyk/Eos3zwEA$ZVVjTITh4RVLUC4muQECkvHb1rlGiL6fuJjUKas/BVM'),
    ('00000000-0000-4000-8000-000000000002', 'alex.instructor@example.com', 'Alex', NULL, 'Instructor', '$argon2id$v=19$m=65536,t=3,p=4$hFrAuw7peeQyk/Eos3zwEA$ZVVjTITh4RVLUC4muQECkvHb1rlGiL6fuJjUKas/BVM'),
    ('00000000-0000-4000-8000-000000000003', 'kyohei.student@example.com', 'Kyohei', NULL, 'Student', '$argon2id$v=19$m=65536,t=3,p=4$hFrAuw7peeQyk/Eos3zwEA$ZVVjTITh4RVLUC4muQECkvHb1rlGiL6fuJjUKas/BVM'),
    ('00000000-0000-4000-8000-000000000004', 'ernest.student@example.com', 'Ernest', NULL, 'Student', '$argon2id$v=19$m=65536,t=3,p=4$hFrAuw7peeQyk/Eos3zwEA$ZVVjTITh4RVLUC4muQECkvHb1rlGiL6fuJjUKas/BVM'),
    ('00000000-0000-4000-8000-000000000005', 'marina.student@example.com', 'Marina', NULL, 'Student', '$argon2id$v=19$m=65536,t=3,p=4$hFrAuw7peeQyk/Eos3zwEA$ZVVjTITh4RVLUC4muQECkvHb1rlGiL6fuJjUKas/BVM'),
    ('00000000-0000-4000-8000-000000000006', 'isaac.student@example.com', 'Isaac', NULL, 'Student', '$argon2id$v=19$m=65536,t=3,p=4$hFrAuw7peeQyk/Eos3zwEA$ZVVjTITh4RVLUC4muQECkvHb1rlGiL6fuJjUKas/BVM');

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

INSERT INTO enrollment (user_id, course_id, term, year) VALUES
    ('00000000-0000-4000-8000-000000000003', 'NRS210', 'Fall', 2026),
    ('00000000-0000-4000-8000-000000000004', 'NRS210', 'Fall', 2026),
    ('00000000-0000-4000-8000-000000000005', 'NRS210', 'Fall', 2026),
    ('00000000-0000-4000-8000-000000000005', 'NRS211', 'Fall', 2026),
    ('00000000-0000-4000-8000-000000000006', 'NRS211', 'Fall', 2026);

INSERT INTO teaches (user_id, course_id) VALUES
    ('00000000-0000-4000-8000-000000000001', 'NRS210'),
    ('00000000-0000-4000-8000-000000000002', 'NRS211');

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

INSERT INTO skill_record (record_id, user_id, skill_id, lab_hours, prework_complete) VALUES
    ('rec-kyohei-002', '00000000-0000-4000-8000-000000000003', '002', 1.0, true),
    ('rec-kyohei-017', '00000000-0000-4000-8000-000000000003', '017', NULL, NULL),
    ('rec-ernest-017', '00000000-0000-4000-8000-000000000004', '017', NULL, NULL),
    ('rec-marina-014', '00000000-0000-4000-8000-000000000005', '014', NULL, NULL),
    ('rec-isaac-002', '00000000-0000-4000-8000-000000000006', '002', NULL, NULL);

-- Handwashing is the check-off the walkthrough describes, and its setting is Simulation.
-- 017 and 014 are passes the same section uses. Ernest's 017 is a retest.
-- Those three attempts had no setting. Skills lab fills the required column.
INSERT INTO attempt (
    attempt_id, record_id, attempt_number, result, feedback, attempted_at, evaluated_by, setting
) VALUES
    (
        'att-kyohei-002', 'rec-kyohei-002', 1, 'pass',
        'Passed handwashing.', '2026-11-01T15:00:00Z',
        '00000000-0000-4000-8000-000000000001', 'Simulation'
    ),
    (
        'att-kyohei-017', 'rec-kyohei-017', 1, 'pass',
        NULL, '2026-10-20T15:00:00Z',
        '00000000-0000-4000-8000-000000000001', 'Skills lab'
    ),
    (
        'att-ernest-017', 'rec-ernest-017', 1, 'retest',
        NULL, '2026-10-20T16:00:00Z',
        '00000000-0000-4000-8000-000000000001', 'Skills lab'
    ),
    (
        'att-marina-014', 'rec-marina-014', 1, 'pass',
        NULL, '2026-10-15T15:00:00Z',
        '00000000-0000-4000-8000-000000000001', 'Skills lab'
    );

INSERT INTO qr_code (token, record_id, expires_at) VALUES
    ('sample-token-kyohei-002', 'rec-kyohei-002', '2026-12-01T00:00:00Z');

INSERT INTO drug (
    drug_id, user_id, generic_name, trade_names, pronunciation,
    pharmacologic_class, therapeutic_class, routes, normal_dosage_range,
    iv_compatibility, common_side_effects
) VALUES (
    'drug-kyohei-acetaminophen', '00000000-0000-4000-8000-000000000003', 'Acetaminophen',
    'Tylenol', NULL, NULL, NULL, 'PO', NULL, NULL, NULL
);

-- active is off, as at the end of the walkthrough.
INSERT INTO patient_case (case_id, user_id, case_name, active) VALUES
    ('case-kyohei-week3-a', '00000000-0000-4000-8000-000000000003', 'Clinical Week 3 Pt A', false);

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
