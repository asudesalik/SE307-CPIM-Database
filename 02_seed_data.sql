USE [CPIM_DB];
SET QUOTED_IDENTIFIER ON;
INSERT INTO dbo.ACADEMIC_TERM (
    term_id, academic_year, term_start, term_end,
    proposal_deadline, bid_deadline, status
)
VALUES (
    1, '2025-2026', '20250901', '20260630',
    '20251001', '2025-10-31T17:00:00', 'Closed'
);
INSERT INTO dbo.ACADEMIC_TERM (
    term_id, academic_year, term_start, term_end,
    proposal_deadline, bid_deadline, status
)
VALUES (
    2, '2026-2027', '20260901', '20270630',
    '20261001', '2026-10-31T17:00:00', 'Active'
);
INSERT INTO dbo.COMPANY (
    company_id, legal_name, registration_no, web_domain, sponsorship_tier
)
VALUES (
    1, 'Orion Data', 'SYN-001', 'orion.example', 'Platinum'
);
INSERT INTO dbo.COMPANY (
    company_id, legal_name, registration_no, web_domain, sponsorship_tier
)
VALUES
    (2, 'Mavi Robotik', 'SYN-002', 'mavi.example', 'Gold'),
    (3, 'Atlas Cloud', 'SYN-003', 'atlas.example', 'Startup'),
    (4, 'Doga Analytics', 'SYN-004', 'doga.example', 'Non-Profit'),
    (5, 'Kuzey Systems', 'SYN-005', 'kuzey.example', 'Gold'),
    (6, 'Acik Teknoloji', 'SYN-006', 'acik.example', 'Startup');

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES (101, 'Deniz Aksoy', 'deniz.aksoy@cpim.example', 'Student');

INSERT INTO dbo.STUDENT (
    user_id, institutional_id, major, gpa, graduation_track
)
VALUES (101, 'STU-001', 'Computer Engineering', 3.20, 'Capstone');

INSERT INTO dbo.STUDENT_ENROLLMENT (
    student_id, term_id, enrollment_semester, enrollment_status, enrolled_at
)
VALUES (101, 1, 'Fall', 'Active', '20250905');

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES
    (102, 'Elif Kaya', 'elif.kaya@cpim.example', 'Student'),
    (103, 'Ece Aydin', 'ece.aydin@cpim.example', 'Student');

INSERT INTO dbo.STUDENT (user_id, institutional_id, major, gpa, graduation_track)
VALUES
    (102, 'STU-002', 'Computer Engineering', 3.45, 'Capstone'),
    (103, 'STU-003', 'Software Engineering', 3.10, 'Capstone');

INSERT INTO dbo.STUDENT_ENROLLMENT (
    student_id, term_id, enrollment_semester, enrollment_status, enrolled_at
)
VALUES
    (102, 1, 'Fall', 'Active', '20250905'),
    (103, 1, 'Fall', 'Active', '20250905');

INSERT INTO dbo.TEAM (
    team_id, term_id, lead_student_id, team_name, team_status, created_at
)
VALUES (1, 1, 101, 'Data Explorers', 'Active', '20251005');

INSERT INTO dbo.TEAM_MEMBER (
    team_id, student_id, term_id, member_slot,
    team_role, invitation_status, joined_at
)
VALUES
    (1, 101, 1, 1, 'Lead',   'Accepted', '20251005'),
    (1, 102, 1, 2, 'Member', 'Accepted', '20251005'),
    (1, 103, 1, 3, 'Member', 'Accepted', '20251005');

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES (201, 'Pinar Yildiz', 'pinar.yildiz@cpim.example', 'Faculty');

INSERT INTO dbo.FACULTY (
    user_id, department, advising_capacity,
    can_review, can_advise, is_coordinator, is_course_admin
)
VALUES (201, 'Computer Engineering', 2, 1, 1, 1, 0);

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES
    (202, 'Onur Keskin', 'onur.keskin@cpim.example', 'Faculty'),
    (203, 'Sevgi Aras', 'sevgi.aras@cpim.example', 'Faculty');

INSERT INTO dbo.FACULTY (
    user_id, department, advising_capacity,
    can_review, can_advise, is_coordinator, is_course_admin
)
VALUES
    (202, 'Computer Engineering', 2, 1, 1, 0, 0),
    (203, 'Software Engineering', 2, 1, 1, 0, 0);

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES
    (204, 'Cem Eren', 'cem.eren@cpim.example', 'Faculty'),
    (205, 'Aylin Tan', 'aylin.tan@cpim.example', 'Faculty'),
    (206, 'Levent Oral', 'levent.oral@cpim.example', 'Faculty'),
    (207, 'Esra Sen', 'esra.sen@cpim.example', 'Faculty'),
    (208, 'Baris Aksu', 'baris.aksu@cpim.example', 'Faculty');

INSERT INTO dbo.FACULTY (
    user_id, department, advising_capacity,
    can_review, can_advise, is_coordinator, is_course_admin
)
VALUES
    (204, 'Computer Engineering', 2, 1, 1, 0, 0),
    (205, 'Software Engineering', 2, 1, 1, 0, 0),
    (206, 'Software Engineering', 3, 1, 1, 0, 0),
    (207, 'Computer Engineering', 1, 1, 1, 0, 0),
    (208, 'Software Engineering', 2, 1, 1, 0, 0);  

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES (301, 'Mina Er', 'mina.er@cpim.example', 'Liaison');

INSERT INTO dbo.LIAISON (user_id, company_id, job_title, is_contract_signer)
VALUES (301, 1, 'Project Lead', 1);

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES
    (302, 'Naz Koru',   'naz.koru@cpim.example',   'Liaison'),
    (303, 'Yalin Yurt', 'yalin.yurt@cpim.example', 'Liaison'),
    (304, 'Seda Okan',  'seda.okan@cpim.example',  'Liaison'),
    (305, 'Kerem Erol', 'kerem.erol@cpim.example', 'Liaison'),
    (306, 'Nehir Alp',  'nehir.alp@cpim.example',  'Liaison'),
    (307, 'Canan Alp',  'canan.alp@cpim.example',  'Liaison'),
    (308, 'Berk Ova',   'berk.ova@cpim.example',   'Liaison');

INSERT INTO dbo.LIAISON (user_id, company_id, job_title, is_contract_signer)
VALUES
    (302, 2, 'Project Lead', 1),
    (303, 3, 'Project Lead', 1),
    (304, 4, 'Project Lead', 1),
    (305, 5, 'Project Lead', 1),
    (306, 6, 'Project Lead', 1),
    (307, 1, 'Technical Mentor', 0),
    (308, 2, 'Technical Mentor', 0);
    
INSERT INTO dbo.SKILL (skill_id, skill_name, skill_category)
VALUES
    (1, 'SQL', 'Technical'),
    (2, 'Python', 'Technical'),
    (3, 'Java', 'Technical'),
    (4, 'Docker', 'Technical'),
    (5, 'Data Visualization', 'Technical'),
    (6, 'Embedded Systems', 'Technical');

INSERT INTO dbo.STUDENT_SKILL (student_id, skill_id, proficiency_level)
VALUES
    (101, 1, 'Advanced'),
    (101, 2, 'Intermediate'),
    (102, 2, 'Advanced'),
    (102, 5, 'Intermediate'),
    (103, 3, 'Advanced');

INSERT INTO dbo.PROJECT_PROPOSAL (
    proposal_id, term_id, proposed_by_user_id, company_id, status, created_at
)
VALUES (1, 1, 301, 1, 'Pending Review', '20250920');

INSERT INTO dbo.PROPOSAL_VERSION (
    proposal_id, version_no, title, abstract, problem_statement,
    expected_deliverables, budget, nda_required, ip_retained,
    open_source, submitted_at
)
VALUES (
    1, 1, 'Inventory Analytics Dashboard',
    'A dashboard for monitoring warehouse inventory.',
    'Warehouse staff need a way to identify products at risk of running out.',
    'A SQL database, a dashboard, and a short user guide.',
    5000.00, 0, 0, 1, '20250920'
);

INSERT INTO dbo.PROPOSAL_REVIEW (
    proposal_id, version_no, reviewer_id, assigned_at,
    technical_depth_score, feasibility_score, educational_value_score,
    recommendation, feedback, reviewed_at
)
VALUES
    (1, 1, 202, '20250921', 85, 90, 88,
     'Approve', 'The project scope fits the semester.', '20250923'),
    (1, 1, 203, '20250921', 88, 86, 92,
     'Approve', 'The dashboard provides a clear learning objective.', '20250924');

UPDATE dbo.PROJECT_PROPOSAL
SET status = 'Approved',
    approved_by_faculty_id = 201,
    approved_at = '20250925'
WHERE proposal_id = 1;

INSERT INTO dbo.PROPOSAL_REQUIREMENT (
    proposal_id, version_no, requirement_no,
    skill_id, requirement_type, description
)
VALUES
    (1, 1, 1, 1, 'Required Skill', 'SQL for querying inventory data'),
    (1, 1, 2, 2, 'Required Skill', 'Python for preparing inventory data');

INSERT INTO dbo.PROJECT_PROPOSAL (
    proposal_id, term_id, proposed_by_user_id, company_id, status, created_at
)
VALUES
    (2, 1, 302, 2, 'Pending Review', '20250921'),
    (3, 1, 303, 3, 'Pending Review', '20250922');

INSERT INTO dbo.PROPOSAL_VERSION (
    proposal_id, version_no, title, abstract, problem_statement,
    expected_deliverables, budget, nda_required, ip_retained,
    open_source, submitted_at
)
VALUES
    (2, 1, 'Robot Fleet Monitor',
     'A dashboard to monitor warehouse robots.',
     'Operators need to identify robots that stop reporting.',
     'A monitoring dashboard and a demo.', 6500.00, 1, 0, 0, '20250921'),
    (3, 1, 'Cloud Cost Tracker',
     'A tool for tracking cloud spending.',
     'Teams need to spot unexpected increases in cloud costs.',
     'A cost report and a dashboard.', 4000.00, 0, 0, 1, '20250922');

INSERT INTO dbo.PROPOSAL_REVIEW (
    proposal_id, version_no, reviewer_id, assigned_at,
    technical_depth_score, feasibility_score, educational_value_score,
    recommendation, feedback, reviewed_at
)
VALUES
    (2, 1, 202, '20250923', 88, 84, 90,
     'Approve', 'The robot monitoring scope is feasible.', '20250925'),
    (2, 1, 203, '20250923', 91, 86, 89,
     'Approve', 'The demo can show missing robot signals.', '20250926'),
    (3, 1, 202, '20250923', 84, 92, 87,
     'Approve', 'Sample billing data supports the analysis.', '20250925'),
    (3, 1, 203, '20250923', 86, 88, 91,
     'Approve', 'The reporting goals are clear.', '20250926');

UPDATE dbo.PROJECT_PROPOSAL
SET status = 'Approved',
    approved_by_faculty_id = 201,
    approved_at = '20250927'
WHERE proposal_id IN (2, 3);

EXEC sys.sp_set_session_context @key = N'CPIM_SEED_MODE', @value = 1;

BEGIN TRY
    INSERT INTO dbo.BID (
        team_id, proposal_id, priority_rank, pitch_statement,
        nda_ip_agreed, submitted_at
    )
    VALUES
        (1, 1, 1, 'Our team can build the inventory dashboard.', 1, '20251015'),
        (1, 2, 2, 'We can build a robot monitoring prototype.', 1, '20251015'),
        (1, 3, 3, 'We can analyze cloud spending patterns.', 1, '20251015');
END TRY
BEGIN CATCH
    EXEC sys.sp_set_session_context @key = N'CPIM_SEED_MODE', @value = NULL;
    THROW;
END CATCH;

EXEC sys.sp_set_session_context @key = N'CPIM_SEED_MODE', @value = NULL;

INSERT INTO dbo.PROJECT_ALLOCATION (
    allocation_id, proposal_id, team_id, advisor_id,
    assignment_method, allocation_status, suggested_at
)
VALUES (1, 1, 1, 201, 'Algorithm', 'Suggested', '20251101');

INSERT INTO dbo.PROJECT_LIAISON (allocation_id, liaison_id, liaison_role)
VALUES (1, 301, 'Primary');

UPDATE dbo.PROJECT_ALLOCATION
SET allocation_status = 'Active',
    confirmed_by_faculty_id = 201,
    allocated_at = '20251102'
WHERE allocation_id = 1;

INSERT INTO dbo.MILESTONE (
    milestone_id, term_id, milestone_no, semester, name,
    open_date, deadline, late_penalty_per_day,
    weight_percent, faculty_weight, industry_weight
)
VALUES
    (1, 1, 1, 'Fall',   'Project Plan',
     '20251103', '2025-11-21T17:00:00', 5.00, 20.00, 60.00, 40.00),
    (2, 1, 2, 'Fall',   'Prototype Demo',
     '20251124', '2026-01-09T17:00:00', 5.00, 30.00, 60.00, 40.00),
    (3, 1, 3, 'Spring', 'Final Delivery',
     '20260209', '2026-05-22T17:00:00', 5.00, 50.00, 60.00, 40.00);

INSERT INTO dbo.RUBRIC_CRITERION (
    milestone_id, criterion_no, criterion_name,
    max_points, weight_percent, evaluator_type
)
VALUES
    (1, 1, 'Technical plan',   100, 60, 'Faculty'),
    (1, 2, 'Project schedule', 100, 40, 'Faculty'),
    (1, 3, 'Business fit',     100, 70, 'Industry'),
    (1, 4, 'Usability plan',   100, 30, 'Industry');

INSERT INTO dbo.RUBRIC_CRITERION (
    milestone_id, criterion_no, criterion_name,
    max_points, weight_percent, evaluator_type
)
VALUES
    (2, 1, 'Prototype functionality', 100, 65, 'Faculty'),
    (2, 2, 'Technical demo',          100, 35, 'Faculty'),
    (2, 3, 'Workflow fit',            100, 60, 'Industry'),
    (2, 4, 'Ease of use',             100, 40, 'Industry'),
    (3, 1, 'Implementation quality', 100, 70, 'Faculty'),
    (3, 2, 'Technical documentation',100, 30, 'Faculty'),
    (3, 3, 'Business value',          100, 70, 'Industry'),
    (3, 4, 'Handover readiness',      100, 30, 'Industry');

INSERT INTO dbo.SUBMISSION (
    submission_id, team_id, milestone_id,
    uploaded_by_student_id, version_no, submitted_at
)
VALUES
    (1, 1, 1, 101, 1, '2025-11-20T14:00:00'),
    (2, 1, 2, 102, 1, '2026-01-11T17:00:00'),
    (3, 1, 3, 103, 1, '2026-05-22T15:00:00');

INSERT INTO dbo.SUBMISSION_COMPONENT (
    submission_id, component_no, component_type,
    file_name, url_or_path, uploaded_at
)
VALUES
    (1, 1, 'Document', 'project-plan.pdf',
     'https://cpim.example/data-explorers/project-plan.pdf', '2025-11-20T14:00:00'),
    (2, 1, 'Video', 'prototype-demo.mp4',
     'https://cpim.example/data-explorers/prototype-demo.mp4', '2026-01-11T17:00:00'),
    (3, 1, 'Repository', NULL,
     'https://cpim.example/data-explorers/repository', '2026-05-22T15:00:00');

INSERT INTO dbo.EVALUATION (
    evaluation_id, submission_id, evaluator_id, evaluator_type,
    overall_comment, risk_flag, risk_note, evaluated_at
)
VALUES
    (1, 1, 201, 'Faculty',  'The plan is clear and realistic.',
     'Green', NULL, '20251122'),
    (2, 1, 301, 'Industry', 'The plan addresses the main warehouse needs.',
     'Green', NULL, '20251122'),
    (3, 2, 201, 'Faculty',  'The core prototype works, but testing is incomplete.',
     'Yellow', 'Several data validation tests are missing.', '20260112'),
    (4, 2, 301, 'Industry', 'Stock alerts failed during the demo.',
     'Red', 'Unreliable alerts could hide low stock.', '20260112'),
    (5, 3, 201, 'Faculty',  'The final version resolves the major issues.',
     'Green', NULL, '20260523'),
    (6, 3, 301, 'Industry', 'The dashboard is ready for a pilot.',
     'Green', NULL, '20260523');

INSERT INTO dbo.EVALUATION_SCORE (
    evaluation_id, criterion_no, milestone_id, score, feedback
)
VALUES
    (1, 1, 1, 88, 'The technical plan covers the main requirements.'),
    (1, 2, 1, 90, 'The schedule leaves time for testing.'),
    (2, 3, 1, 92, 'The plan addresses warehouse priorities.'),
    (2, 4, 1, 85, 'The interface plan is easy to follow.'),
    (3, 1, 2, 70, 'The core features work, but validation is incomplete.'),
    (3, 2, 2, 65, 'The demo did not cover failure cases.'),
    (4, 3, 2, 55, 'Stock alerts failed in the warehouse workflow.'),
    (4, 4, 2, 60, 'Alert messages need clearer instructions.'),
    (5, 1, 3, 92, 'The final system handles invalid input correctly.'),
    (5, 2, 3, 89, 'The documentation explains setup and testing.'),
    (6, 3, 3, 94, 'The dashboard supports daily inventory decisions.'),
    (6, 4, 3, 90, 'The handover materials are ready for a pilot.');

INSERT INTO dbo.PEER_ADJUSTMENT (evaluation_id, student_id, multiplier)
SELECT e.evaluation_id, tm.student_id, 1.00
FROM dbo.EVALUATION AS e
JOIN dbo.SUBMISSION AS s
    ON s.submission_id = e.submission_id
JOIN dbo.TEAM_MEMBER AS tm
    ON tm.team_id = s.team_id
WHERE e.evaluation_id BETWEEN 1 AND 6
  AND tm.student_id IN (101, 102, 103)
  AND tm.invitation_status = 'Accepted'
  AND tm.joined_at <= s.submitted_at
  AND (tm.left_at IS NULL OR tm.left_at >= s.submitted_at);

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
VALUES
    (104, 'Arda Kurt',   'arda.kurt@cpim.example',   'Student'),
    (105, 'Selin Demir', 'selin.demir@cpim.example', 'Student'),
    (106, 'Can Yilmaz',  'can.yilmaz@cpim.example',  'Student');

INSERT INTO dbo.STUDENT (user_id, institutional_id, major, gpa, graduation_track)
VALUES
    (104, 'STU-004', 'Computer Engineering', 3.15, 'Capstone'),
    (105, 'STU-005', 'Software Engineering', 3.55, 'Capstone'),
    (106, 'STU-006', 'Computer Engineering', 2.90, 'Capstone');

INSERT INTO dbo.STUDENT_ENROLLMENT (
    student_id, term_id, enrollment_semester, enrollment_status, enrolled_at
)
VALUES
    (104, 2, 'Fall', 'Active', '20260905'),
    (105, 2, 'Fall', 'Active', '20260905'),
    (106, 2, 'Fall', 'Active', '20260905');

INSERT INTO dbo.TEAM (
    team_id, term_id, lead_student_id, team_name, team_status, created_at
)
VALUES (2, 2, 104, 'Cloud Builders', 'Active', '20261005');

INSERT INTO dbo.TEAM_MEMBER (
    team_id, student_id, term_id, member_slot,
    team_role, invitation_status, joined_at
)
VALUES
    (2, 104, 2, 1, 'Lead',   'Accepted', '20261005'),
    (2, 105, 2, 2, 'Member', 'Accepted', '20261005'),
    (2, 106, 2, 3, 'Member', 'Accepted', '20261005');

INSERT INTO dbo.[USER] (user_id, full_name, email, user_role)
SELECT
    ids.user_id,
    CONCAT('Sample Student ', ids.user_id),
    CONCAT('student', ids.user_id, '@cpim.example'),
    'Student'
FROM (VALUES
    (107), (108), (109), (110), (111), (112),
    (113), (114), (115), (116), (117), (118),
    (119), (120), (121), (122), (123), (124),
    (125), (126), (127), (128), (129), (130)
) AS ids(user_id);

INSERT INTO dbo.STUDENT (
    user_id, institutional_id, major, gpa, graduation_track
)
SELECT
    u.user_id,
    CONCAT('STU-', RIGHT(CONCAT('000', u.user_id - 100), 3)),
    CASE WHEN u.user_id % 2 = 0
         THEN 'Computer Engineering'
         ELSE 'Software Engineering'
    END,
    2.50 + (u.user_id - 107) * 0.05,
    'Capstone'
FROM dbo.[USER] AS u
WHERE u.user_id BETWEEN 107 AND 130

  AND u.user_role = 'Student';

INSERT INTO dbo.STUDENT_ENROLLMENT (
    student_id, term_id, enrollment_semester, enrollment_status, enrolled_at
)
SELECT user_id, 2, 'Fall', 'Active', '20260905'
FROM dbo.STUDENT
WHERE user_id BETWEEN 107 AND 130;

INSERT INTO dbo.TEAM (
    team_id, term_id, lead_student_id, team_name, team_status, created_at
)
VALUES
    (3, 2, 107, 'Atlas Coders',    'Active', '20261005'),
    (4, 2, 110, 'Byte Builders',  'Active', '20261005'),
    (5, 2, 113, 'Logic Lab',      'Active', '20261005'),
    (6, 2, 116, 'Code Compass',   'Active', '20261005'),
    (7, 2, 119, 'Pixel Engineers','Active', '20261005'),
    (8, 2, 122, 'System Sparks',  'Active', '20261005');
    
    INSERT INTO dbo.TEAM_MEMBER (
    team_id, student_id, term_id, member_slot,
    team_role, invitation_status, joined_at
)
SELECT
    t.team_id,
    t.lead_student_id + slots.member_slot - 1,
    t.term_id,
    slots.member_slot,
    CASE WHEN slots.member_slot = 1 THEN 'Lead' ELSE 'Member' END,
    'Accepted',
    '20261005'
FROM dbo.TEAM AS t
CROSS JOIN (VALUES (1), (2), (3)) AS slots(member_slot)
WHERE t.team_id BETWEEN 3 AND 8;

INSERT INTO dbo.PROJECT_PROPOSAL (
    proposal_id, term_id, proposed_by_user_id, company_id, status, created_at
)
VALUES
    (4,  2, 301, 1, 'Pending Review', '20260915'),
    (5,  2, 302, 2, 'Pending Review', '20260916'),
    (6,  2, 303, 3, 'Pending Review', '20260917'),
    (7,  2, 304, 4, 'Pending Review', '20260918'),
    (8,  2, 305, 5, 'Pending Review', '20260919'),
    (9,  2, 306, 6, 'Pending Review', '20260920'),
    (10, 2, 307, 1, 'Pending Review', '20260921'),
    (11, 2, 308, 2, 'Pending Review', '20260922'),
    (12, 2, 304, 4, 'Pending Review', '20260923');

INSERT INTO dbo.PROPOSAL_VERSION (
    proposal_id, version_no, title, abstract, problem_statement,
    expected_deliverables, budget, nda_required, ip_retained,
    open_source, submitted_at
)
VALUES
    (4, 1, 'Warehouse Demand Forecast',
     'Forecast weekly product demand.',
     'Stock purchases rely on manual estimates.',
     'A forecasting model and dashboard.', 5500.00, 0, 0, 1, '20260915'),
    (5, 1, 'Robot Maintenance Planner',
     'Plan maintenance for warehouse robots.',
     'Missed service dates cause downtime.',
     'A maintenance calendar and alert system.', 6200.00, 1, 0, 0, '20260916'),
    (6, 1, 'Cloud Resource Audit',
     'Find unused cloud resources.',
     'Idle services increase monthly costs.',
     'An audit tool and savings report.', 4800.00, 0, 0, 1, '20260917'),
    (7, 1, 'Energy Usage Dashboard',
     'Track energy use across facilities.',
     'Managers cannot compare consumption across sites.',
     'A dashboard with daily usage reports.', 4600.00, 0, 0, 1, '20260918'),
    (8, 1, 'Service Ticket Classifier',
     'Group support tickets by topic.',
     'Manual sorting delays assignment.',
     'A ticket classifier and evaluation report.', 5200.00, 1, 0, 0, '20260919'),
    (9, 1, 'Community Event Portal',
     'Publish local events in a shared portal.',
     'Event information is scattered across channels.',
     'A web portal and an editor guide.', 3000.00, 0, 0, 1, '20260920'),
    (10, 1, 'Supplier Performance Tracker',
     'Track supplier delivery performance.',
     'Late deliveries are difficult to compare.',
     'A supplier dashboard and export report.', 4100.00, 0, 0, 1, '20260921'),
    (11, 1, 'Robot Route Simulator',
     'Simulate routes for indoor robots.',
     'Testing every route on site takes too long.',
     'A simulator and route comparison report.', 7000.00, 1, 0, 0, '20260922'),
    (12, 1, 'Sensor Data Quality Monitor',
     'Identify gaps in sensor readings.',
     'Missing readings can distort energy reports.',
     'A data quality dashboard and alert rules.', 4500.00, 0, 0, 1, '20260923');

INSERT INTO dbo.PROPOSAL_REVIEW (
    proposal_id, version_no, reviewer_id, assigned_at,
    technical_depth_score, feasibility_score, educational_value_score,
    recommendation, feedback, reviewed_at
)
SELECT
    pv.proposal_id,
    pv.version_no,
    r.reviewer_id,
    '20260924',
    r.technical_score,
    r.feasibility_score,
    r.educational_score,
    'Approve',
    r.feedback,
    r.reviewed_at
FROM dbo.PROPOSAL_VERSION AS pv
CROSS JOIN (VALUES
    (202, 85, 90, 88, 'The project scope is feasible.', '20260926'),
    (203, 89, 86, 92, 'The deliverables support the learning goals.', '20260927')
) AS r (
    reviewer_id, technical_score, feasibility_score,
    educational_score, feedback, reviewed_at
)
WHERE pv.proposal_id BETWEEN 4 AND 9
  AND pv.version_no = 1;

UPDATE dbo.PROJECT_PROPOSAL
SET status = 'Approved',
    approved_by_faculty_id = 201,
    approved_at = '20260928'
WHERE proposal_id BETWEEN 4 AND 9;

UPDATE dbo.PROJECT_PROPOSAL
SET status = CASE proposal_id
    WHEN 11 THEN 'Revisions Requested'
    WHEN 12 THEN 'Rejected'
END
WHERE proposal_id IN (11, 12);

EXEC sys.sp_set_session_context @key = N'CPIM_SEED_MODE', @value = 1;

BEGIN TRY
    INSERT INTO dbo.BID (
        team_id, proposal_id, priority_rank, pitch_statement,
        nda_ip_agreed, submitted_at
    )
    SELECT
        t.team_id, p.proposal_id, p.priority_rank, p.pitch_statement,
        1, '2026-10-15T14:00:00'
    FROM (VALUES
        (2, 4, 5, 6),
        (3, 4, 6, 7),
        (4, 5, 4, 8),
        (5, 5, 7, 6),
        (6, 6, 8, 4),
        (7, 7, 5, 8),
        (8, 8, 6, 7)
    ) AS t(team_id, first_choice, second_choice, third_choice)
    CROSS APPLY (VALUES
        (t.first_choice,  1, 'Our skills match the core project tasks.'),
        (t.second_choice, 2, 'We can deliver a working prototype.'),
        (t.third_choice,  3, 'We can build and document the solution.')
    ) AS p(proposal_id, priority_rank, pitch_statement);
END TRY
BEGIN CATCH
    EXEC sys.sp_set_session_context @key = N'CPIM_SEED_MODE', @value = NULL;
    THROW;
END CATCH;

EXEC sys.sp_set_session_context @key = N'CPIM_SEED_MODE', @value = NULL;

INSERT INTO dbo.PROJECT_ALLOCATION (
    allocation_id, proposal_id, team_id, advisor_id,
    assignment_method, allocation_status, suggested_at, override_reason
)
VALUES (
    2, 8, 2, 201,
    'Manual', 'Suggested', '20261101',
    'The coordinator selected a project outside the team''s top three preferences.'
);

INSERT INTO dbo.PROJECT_LIAISON (allocation_id, liaison_id, liaison_role)
VALUES (2, 305, 'Primary');

UPDATE dbo.PROJECT_ALLOCATION
SET allocation_status = 'Active',
    confirmed_by_faculty_id = 201,
    allocated_at = '20261102'
WHERE allocation_id = 2;

-- Additional skill requirements for approved proposals
INSERT INTO dbo.PROPOSAL_REQUIREMENT (
    proposal_id,
    version_no,
    requirement_no,
    skill_id,
    requirement_type,
    description
)
VALUES
    (2, 1, 1, 6, 'Required Skill', 'Robot monitoring'),
    (2, 1, 2, 2, 'Required Skill', 'Robot data processing'),
    (3, 1, 1, 4, 'Required Skill', 'Container management'),
    (3, 1, 2, 1, 'Required Skill', 'Cloud cost analysis'),
    (4, 1, 1, 2, 'Required Skill', 'Demand forecasting'),
    (4, 1, 2, 1, 'Required Skill', 'Warehouse data queries'),
    (5, 1, 1, 6, 'Required Skill', 'Robot system knowledge'),
    (5, 1, 2, 3, 'Required Skill', 'Maintenance application'),
    (6, 1, 1, 4, 'Required Skill', 'Container auditing'),
    (6, 1, 2, 2, 'Required Skill', 'Audit automation'),
    (7, 1, 1, 1, 'Required Skill', 'Energy data queries'),
    (7, 1, 2, 5, 'Required Skill', 'Energy dashboard'),
    (8, 1, 1, 2, 'Required Skill', 'Ticket classification'),
    (8, 1, 2, 1, 'Required Skill', 'Ticket data management'),
    (9, 1, 1, 3, 'Required Skill', 'Portal development'),
    (9, 1, 2, 1, 'Required Skill', 'Event data management');
    
-- Seed verisini dogrula
EXEC dbo.usp_ValidateUserSubtypes;
EXEC dbo.usp_ValidateEvaluationCompleteness;