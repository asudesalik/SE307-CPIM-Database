-- SE307 Database Management Systems
-- CPIM - Part 2
-- Phase 3: Business Reporting Queries

USE CPIM_DB;
GO

-- Query 1: Public Project Catalogue
-- Lists approved projects in the active academic year.

WITH LatestVersion AS (
    SELECT
        proposal_id,
        MAX(version_no) AS version_no
    FROM CPIM_DB.dbo.PROPOSAL_VERSION
    GROUP BY proposal_id
),
RequiredSkills AS (
    SELECT
        r.proposal_id,
        r.version_no,
        STRING_AGG(s.skill_name, ', ')
            WITHIN GROUP (ORDER BY s.skill_name)
            AS required_skills
    FROM CPIM_DB.dbo.PROPOSAL_REQUIREMENT AS r
    INNER JOIN CPIM_DB.dbo.SKILL AS s
        ON r.skill_id = s.skill_id
    WHERE r.requirement_type = 'Required Skill'
    GROUP BY r.proposal_id, r.version_no
)
SELECT
    p.proposal_id,
    v.title AS project_title,
    c.legal_name AS company_name,
    c.sponsorship_tier,
    COALESCE(u.email, proposer.email)
        AS contact_email,
    rs.required_skills
FROM CPIM_DB.dbo.PROJECT_PROPOSAL AS p
INNER JOIN CPIM_DB.dbo.ACADEMIC_TERM AS a
    ON p.term_id = a.term_id
INNER JOIN LatestVersion AS lv
    ON p.proposal_id = lv.proposal_id
INNER JOIN CPIM_DB.dbo.PROPOSAL_VERSION AS v
    ON lv.proposal_id = v.proposal_id
    AND lv.version_no = v.version_no
LEFT JOIN CPIM_DB.dbo.COMPANY AS c
    ON p.company_id = c.company_id
LEFT JOIN CPIM_DB.dbo.PROJECT_ALLOCATION AS pa
    ON p.proposal_id = pa.proposal_id
    AND pa.allocation_status = 'Active'
LEFT JOIN CPIM_DB.dbo.PROJECT_LIAISON AS pl
    ON pa.allocation_id = pl.allocation_id
    AND pl.liaison_role = 'Primary'
LEFT JOIN CPIM_DB.dbo.[USER] AS u
    ON pl.liaison_id = u.user_id
LEFT JOIN CPIM_DB.dbo.LIAISON AS l
    ON p.proposed_by_user_id = l.user_id
    AND p.company_id = l.company_id
LEFT JOIN CPIM_DB.dbo.[USER] AS proposer
    ON l.user_id = proposer.user_id
LEFT JOIN RequiredSkills AS rs
    ON v.proposal_id = rs.proposal_id
    AND v.version_no = rs.version_no
WHERE p.status = 'Approved'
    AND a.status = 'Active'
ORDER BY v.title;

-- Query 2: Unmatched Proposals & At-Risk Teams

SELECT
    'Unmatched Proposal' AS report_type,
    p.proposal_id AS entity_id,
    v.title AS entity_name
FROM CPIM_DB.dbo.PROJECT_PROPOSAL AS p
INNER JOIN CPIM_DB.dbo.PROPOSAL_VERSION AS v
    ON p.proposal_id = v.proposal_id
WHERE p.status = 'Approved'
    AND v.version_no = (
        SELECT MAX(v2.version_no)
        FROM CPIM_DB.dbo.PROPOSAL_VERSION AS v2
        WHERE v2.proposal_id = p.proposal_id
    )
    AND NOT EXISTS (
        SELECT 1
        FROM CPIM_DB.dbo.BID AS b
        WHERE b.proposal_id = p.proposal_id
    )

UNION ALL

SELECT
    'At-Risk Team' AS report_type,
    t.team_id AS entity_id,
    t.team_name AS entity_name
FROM CPIM_DB.dbo.TEAM AS t
WHERE t.team_status = 'Active'
    AND EXISTS (
        SELECT 1
        FROM CPIM_DB.dbo.BID AS b
        WHERE b.team_id = t.team_id
    )
    AND NOT EXISTS (
        SELECT 1
        FROM CPIM_DB.dbo.PROJECT_ALLOCATION AS pa
        WHERE pa.team_id = t.team_id
            AND pa.allocation_status = 'Active'
    )
ORDER BY report_type, entity_id;

-- Query 3: Bidding Popularity & Competition Index

SELECT
    p.proposal_id,
    v.title AS project_title,
    COUNT(DISTINCT b.team_id) AS total_bidding_teams,

    COUNT(DISTINCT CASE
        WHEN b.priority_rank = 1 THEN b.team_id
    END) AS first_priority_bids,

    CAST(
        COUNT(DISTINCT b.team_id) / 1.0
        AS DECIMAL(10,2)
    ) AS competition_index

FROM CPIM_DB.dbo.PROJECT_PROPOSAL AS p

INNER JOIN CPIM_DB.dbo.PROPOSAL_VERSION AS v
    ON p.proposal_id = v.proposal_id

LEFT JOIN CPIM_DB.dbo.BID AS b
    ON p.proposal_id = b.proposal_id

WHERE p.status = 'Approved'
    AND v.version_no = (
        SELECT MAX(v2.version_no)
        FROM CPIM_DB.dbo.PROPOSAL_VERSION AS v2
        WHERE v2.proposal_id = p.proposal_id
    )

GROUP BY
    p.proposal_id,
    v.title

ORDER BY
    competition_index DESC,
    first_priority_bids DESC,
    p.proposal_id;

-- Query 4: Faculty Advising Workload & Capacity Audit

SELECT
    f.user_id AS faculty_id,
    u.full_name AS faculty_name,
    f.department,
    f.advising_capacity,

    COUNT(DISTINCT pa.team_id) AS assigned_teams,

    f.advising_capacity - COUNT(DISTINCT pa.team_id)
        AS remaining_capacity,

    CASE
        WHEN COUNT(DISTINCT pa.team_id) = 0
            THEN 'Inactive'
        WHEN COUNT(DISTINCT pa.team_id) >= f.advising_capacity
            THEN 'Full'
        ELSE 'Available'
    END AS workload_status

FROM CPIM_DB.dbo.FACULTY AS f

INNER JOIN CPIM_DB.dbo.[USER] AS u
    ON f.user_id = u.user_id

LEFT JOIN CPIM_DB.dbo.PROJECT_ALLOCATION AS pa
    ON f.user_id = pa.advisor_id
    AND pa.allocation_status = 'Active'

GROUP BY
    f.user_id,
    u.full_name,
    f.department,
    f.advising_capacity

ORDER BY f.user_id;

-- Query 5: Milestone Submission Compliance & Penalty Report
-- Selected milestone: Prototype Demo (ID = 2)
-- Late days are calculated using calendar-day differences.

SELECT
    t.team_name,
    v.title AS project_title,
    m.name AS milestone_name,
    m.deadline,
    s.submitted_at,

    CASE
        WHEN s.submitted_at > m.deadline
        THEN DATEDIFF(DAY, m.deadline, s.submitted_at)
        ELSE 0
    END AS days_overdue,

    m.late_penalty_per_day,

    CASE
        WHEN s.submitted_at > m.deadline
        THEN DATEDIFF(DAY, m.deadline, s.submitted_at)
             * m.late_penalty_per_day
        ELSE 0
    END AS total_penalty_percent

FROM CPIM_DB.dbo.SUBMISSION AS s

INNER JOIN CPIM_DB.dbo.MILESTONE AS m
    ON s.milestone_id = m.milestone_id

INNER JOIN CPIM_DB.dbo.TEAM AS t
    ON s.team_id = t.team_id

INNER JOIN CPIM_DB.dbo.PROJECT_ALLOCATION AS pa
    ON t.team_id = pa.team_id
    AND pa.allocation_status = 'Active'

INNER JOIN CPIM_DB.dbo.PROPOSAL_VERSION AS v
    ON pa.proposal_id = v.proposal_id

WHERE m.milestone_id =2
    AND v.version_no = (
        SELECT MAX(v2.version_no)
        FROM CPIM_DB.dbo.PROPOSAL_VERSION AS v2
        WHERE v2.proposal_id = pa.proposal_id
    )

ORDER BY t.team_name, s.submitted_at;

-- Query 6: Comprehensive Milestone Gradebook
-- Calculates weighted milestone grades after late penalties.

WITH LatestSubmission AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY team_id, milestone_id
            ORDER BY version_no DESC
        ) AS rn
    FROM CPIM_DB.dbo.SUBMISSION
    WHERE milestone_id = 2
),

EvaluatorGrades AS (
    SELECT
        e.submission_id,
        e.evaluation_id,
        e.evaluator_type,
        SUM(
            1.0 * es.score / NULLIF(rc.max_points, 0)
            * rc.weight_percent
        ) AS evaluator_grade
    FROM CPIM_DB.dbo.EVALUATION AS e

    INNER JOIN CPIM_DB.dbo.EVALUATION_SCORE AS es
        ON e.evaluation_id = es.evaluation_id

    INNER JOIN CPIM_DB.dbo.RUBRIC_CRITERION AS rc
        ON es.milestone_id = rc.milestone_id
        AND es.criterion_no = rc.criterion_no
        AND e.evaluator_type = rc.evaluator_type

    GROUP BY
        e.submission_id,
        e.evaluation_id,
        e.evaluator_type
),

SubmissionGrades AS (
    SELECT
        submission_id,
        AVG(CASE
            WHEN evaluator_type = 'Faculty'
            THEN evaluator_grade
        END) AS faculty_score,

        AVG(CASE
            WHEN evaluator_type = 'Industry'
            THEN evaluator_grade
        END) AS industry_score

    FROM EvaluatorGrades
    GROUP BY submission_id
),

WeightedGrades AS (
    SELECT
        t.team_name,
        m.name AS milestone_name,
        sg.faculty_score,
        sg.industry_score,
        m.faculty_weight,
        m.industry_weight,

        (
            sg.faculty_score * m.faculty_weight
            + sg.industry_score * m.industry_weight
        ) / 100.0 AS weighted_grade,

        CASE
            WHEN s.submitted_at > m.deadline
            THEN DATEDIFF(DAY, m.deadline, s.submitted_at)
                 * m.late_penalty_per_day
            ELSE 0
        END AS late_penalty_percent

    FROM LatestSubmission AS s

    INNER JOIN CPIM_DB.dbo.TEAM AS t
        ON s.team_id = t.team_id

    INNER JOIN CPIM_DB.dbo.MILESTONE AS m
        ON s.milestone_id = m.milestone_id

    LEFT JOIN SubmissionGrades AS sg
        ON s.submission_id = sg.submission_id

    WHERE s.rn = 1
)

SELECT
    team_name,
    milestone_name,
    ROUND(faculty_score, 2) AS faculty_score,
    ROUND(industry_score, 2) AS industry_score,
    faculty_weight,
    industry_weight,
    ROUND(weighted_grade, 2) AS weighted_grade,
    late_penalty_percent,

    ROUND(
        weighted_grade *
        (1 - late_penalty_percent / 100.0),
        2
    ) AS final_milestone_grade

FROM WeightedGrades
ORDER BY team_name;

-- Query 7: Industry Demand vs Student Skill Supply
-- Compares industry skill requirements with student skills.

WITH LatestVersion AS (
    SELECT
        proposal_id,
        MAX(version_no) AS version_no
    FROM CPIM_DB.dbo.PROPOSAL_VERSION
    GROUP BY proposal_id
),

SkillDemand AS (
    SELECT
        pr.skill_id,
        COUNT(DISTINCT p.proposal_id) AS demand_count

    FROM CPIM_DB.dbo.PROPOSAL_REQUIREMENT AS pr

    INNER JOIN CPIM_DB.dbo.PROJECT_PROPOSAL AS p
        ON pr.proposal_id = p.proposal_id

    INNER JOIN LatestVersion AS lv
        ON pr.proposal_id = lv.proposal_id
        AND pr.version_no = lv.version_no

    WHERE p.status = 'Approved'
        AND p.company_id IS NOT NULL
        AND pr.requirement_type = 'Required Skill'

    GROUP BY pr.skill_id
),

SkillSupply AS (
    SELECT
        skill_id,
        COUNT(DISTINCT student_id) AS supply_count

    FROM CPIM_DB.dbo.STUDENT_SKILL

    GROUP BY skill_id
)

SELECT
    s.skill_id,
    s.skill_name,

    COALESCE(d.demand_count, 0) AS industry_demand,

    COALESCE(ss.supply_count, 0) AS student_supply,

    CAST(
        1.0 * COALESCE(ss.supply_count, 0)
        / NULLIF(d.demand_count, 0)
        AS DECIMAL(10, 2)
    ) AS supply_demand_ratio

FROM CPIM_DB.dbo.SKILL AS s

LEFT JOIN SkillDemand AS d
    ON s.skill_id = d.skill_id

LEFT JOIN SkillSupply AS ss
    ON s.skill_id = ss.skill_id

ORDER BY supply_demand_ratio ASC, s.skill_name;

-- Query 8: High-Risk Team Early Warning Monitor

WITH EvaluatorGrades AS (
    SELECT
        e.evaluation_id,
        e.submission_id,
        e.evaluator_type,
        SUM(
            es.score * 100.0 / rc.max_points
            * rc.weight_percent
        ) / NULLIF(SUM(rc.weight_percent), 0)
            AS evaluator_grade
    FROM CPIM_DB.dbo.EVALUATION AS e
    INNER JOIN CPIM_DB.dbo.EVALUATION_SCORE AS es
        ON e.evaluation_id = es.evaluation_id
    INNER JOIN CPIM_DB.dbo.RUBRIC_CRITERION AS rc
        ON es.milestone_id = rc.milestone_id
        AND es.criterion_no = rc.criterion_no
    GROUP BY
        e.evaluation_id,
        e.submission_id,
        e.evaluator_type
),
SubmissionGrades AS (
    SELECT
        submission_id,
        AVG(CASE WHEN evaluator_type = 'Faculty'
            THEN evaluator_grade END) AS faculty_grade,
        AVG(CASE WHEN evaluator_type = 'Industry'
            THEN evaluator_grade END) AS industry_grade
    FROM EvaluatorGrades
    GROUP BY submission_id
),
MilestoneGrades AS (
    SELECT
        s.team_id,
        s.milestone_id,
        m.milestone_no,
        m.name AS milestone_name,
        (
            sg.faculty_grade * m.faculty_weight
            + sg.industry_grade * m.industry_weight
        ) / 100.0 AS average_grade,
        ROW_NUMBER() OVER (
            PARTITION BY s.team_id, s.milestone_id
            ORDER BY s.version_no DESC
        ) AS version_rank
    FROM CPIM_DB.dbo.SUBMISSION AS s
    INNER JOIN CPIM_DB.dbo.MILESTONE AS m
        ON s.milestone_id = m.milestone_id
    INNER JOIN SubmissionGrades AS sg
        ON s.submission_id = sg.submission_id
    WHERE sg.faculty_grade IS NOT NULL
        AND sg.industry_grade IS NOT NULL
),
GradeComparison AS (
    SELECT
        *,
        LAG(average_grade) OVER (
            PARTITION BY team_id
            ORDER BY milestone_no
        ) AS previous_grade,
        ROW_NUMBER() OVER (
            PARTITION BY team_id
            ORDER BY milestone_no DESC
        ) AS latest_rank
    FROM MilestoneGrades
    WHERE version_rank = 1
),
RiskFlags AS (
    SELECT
        s.team_id,
        s.milestone_id,
        STRING_AGG(
            CAST(CONCAT(e.risk_flag, ': ', e.risk_note)
                AS NVARCHAR(MAX)),
            ' | '
        ) AS risk_notes
    FROM CPIM_DB.dbo.EVALUATION AS e
    INNER JOIN CPIM_DB.dbo.SUBMISSION AS s
        ON e.submission_id = s.submission_id
    WHERE e.risk_flag IN ('Yellow', 'Red')
    GROUP BY s.team_id, s.milestone_id
)
SELECT
    t.team_name,
    u.full_name AS faculty_advisor,
    m.name AS milestone_name,
    ROUND(g.average_grade, 2) AS current_average_grade,
    ROUND(g.previous_grade, 2) AS previous_grade,
    ROUND(g.previous_grade - g.average_grade, 2)
        AS grade_drop,
    r.risk_notes
FROM GradeComparison AS g
FULL OUTER JOIN RiskFlags AS r
    ON g.team_id = r.team_id
    AND g.milestone_id = r.milestone_id
INNER JOIN CPIM_DB.dbo.TEAM AS t
    ON t.team_id = COALESCE(g.team_id, r.team_id)
INNER JOIN CPIM_DB.dbo.MILESTONE AS m
    ON m.milestone_id =
        COALESCE(g.milestone_id, r.milestone_id)
LEFT JOIN CPIM_DB.dbo.PROJECT_ALLOCATION AS pa
    ON t.team_id = pa.team_id
    AND pa.allocation_status = 'Active'
LEFT JOIN CPIM_DB.dbo.[USER] AS u
    ON pa.advisor_id = u.user_id
WHERE r.team_id IS NOT NULL
    OR (
        g.latest_rank = 1
        AND g.previous_grade - g.average_grade > 15
    )
ORDER BY t.team_name, m.milestone_no;