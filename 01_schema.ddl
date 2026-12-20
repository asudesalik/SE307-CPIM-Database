-- CPIM Part 2: Database Schema
-- Database: Microsoft SQL Server
SET QUOTED_IDENTIFIER ON;
GO
IF DB_ID(N'CPIM_DB') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE [CPIM_DB]');
END;
GO

USE [CPIM_DB];
GO
CREATE TABLE [USER] (
    user_id INT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    user_role VARCHAR(30) NOT NULL,

    CONSTRAINT PK_USER PRIMARY KEY (user_id),
    CONSTRAINT UQ_USER_email UNIQUE (email),
    CONSTRAINT CK_USER_role
        CHECK (user_role IN ('Student', 'Faculty', 'Liaison'))
);
CREATE TABLE COMPANY (
    company_id INT NOT NULL,
    legal_name VARCHAR(150) NOT NULL,
    registration_no VARCHAR(50) NOT NULL,
    hq_address VARCHAR(255) NULL,
    web_domain VARCHAR(100) NULL,
    sponsorship_tier VARCHAR(50) NOT NULL,

    CONSTRAINT PK_COMPANY PRIMARY KEY (company_id),
    CONSTRAINT UQ_COMPANY_registration_no UNIQUE (registration_no),
    CONSTRAINT CK_COMPANY_sponsorship_tier
        CHECK (sponsorship_tier IN ('Platinum', 'Gold', 'Startup', 'Non-Profit'))
);

CREATE UNIQUE INDEX UQ_COMPANY_web_domain
    ON COMPANY(web_domain)
    WHERE web_domain IS NOT NULL;
    
CREATE TABLE LIAISON (
    user_id INT NOT NULL,
    company_id INT NOT NULL,
    job_title VARCHAR(100) NULL,
    is_contract_signer BIT NOT NULL,

    CONSTRAINT PK_LIAISON PRIMARY KEY (user_id),

    -- Kullanıcı kaydını korur; liaison satırının sahipsiz kalmasını önler.
    CONSTRAINT FK_LIAISON_USER FOREIGN KEY (user_id)
        REFERENCES [USER](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Liaison bağlıyken şirket kaydının silinmesini önler.
    CONSTRAINT FK_LIAISON_COMPANY FOREIGN KEY (company_id)
        REFERENCES COMPANY(company_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE ACADEMIC_TERM (
    term_id INT NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    term_start DATE NOT NULL,
    term_end DATE NOT NULL,
    proposal_deadline DATE NOT NULL,
    bid_deadline DATETIME NOT NULL,
    status VARCHAR(30) NULL,

    CONSTRAINT PK_ACADEMIC_TERM PRIMARY KEY (term_id),
    CONSTRAINT UQ_ACADEMIC_TERM_academic_year UNIQUE (academic_year),
    CONSTRAINT CK_ACADEMIC_TERM_dates
        CHECK (term_start < term_end),
    CONSTRAINT CK_ACADEMIC_TERM_deadlines
        CHECK (proposal_deadline <= bid_deadline)
);

CREATE TABLE STUDENT (
    user_id INT NOT NULL,
    institutional_id VARCHAR(20) NOT NULL,
    major VARCHAR(100) NOT NULL,
    gpa DECIMAL(3,2) NOT NULL,
    graduation_track VARCHAR(100) NOT NULL,
    portfolio_url VARCHAR(255) NULL,

    CONSTRAINT PK_STUDENT PRIMARY KEY (user_id),
    CONSTRAINT UQ_STUDENT_institutional_id UNIQUE (institutional_id),
    CONSTRAINT CK_STUDENT_gpa
        CHECK (gpa BETWEEN 0.00 AND 4.00),

    -- Kullanıcı satırı silinerek öğrenci kaydının bağlantısız kalmasını önler.
    CONSTRAINT FK_STUDENT_USER FOREIGN KEY (user_id)
        REFERENCES [USER](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE FACULTY (
    user_id INT NOT NULL,
    department VARCHAR(100) NOT NULL,
    advising_capacity INT NOT NULL,
    can_review BIT NOT NULL,
    can_advise BIT NOT NULL,
    is_coordinator BIT NOT NULL,
    is_course_admin BIT NOT NULL,

    CONSTRAINT PK_FACULTY PRIMARY KEY (user_id),
    CONSTRAINT CK_FACULTY_advising_capacity
        CHECK (advising_capacity >= 0),

    -- Kullanıcı satırı silinerek faculty kaydının bağlantısız kalmasını önler.
    CONSTRAINT FK_FACULTY_USER FOREIGN KEY (user_id)
        REFERENCES [USER](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE STUDENT_ENROLLMENT (
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    enrollment_semester VARCHAR(50) NULL,
    enrollment_status VARCHAR(30) NOT NULL,
    enrolled_at DATETIME NOT NULL,

    CONSTRAINT PK_STUDENT_ENROLLMENT
        PRIMARY KEY (student_id, term_id),

    -- Kayıtlı öğrencinin silinmesi akademik geçmişte kopukluk yaratmasın.
    CONSTRAINT FK_STUDENT_ENROLLMENT_STUDENT FOREIGN KEY (student_id)
        REFERENCES STUDENT(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Kayıtlı olunan akademik yıl silinerek geçmiş kaydı kopmasın.
    CONSTRAINT FK_STUDENT_ENROLLMENT_TERM FOREIGN KEY (term_id)
        REFERENCES ACADEMIC_TERM(term_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE SKILL (
    skill_id INT NOT NULL,
    skill_name VARCHAR(100) NOT NULL,
    skill_category VARCHAR(50) NULL,

    CONSTRAINT PK_SKILL PRIMARY KEY (skill_id),
    CONSTRAINT UQ_SKILL_skill_name UNIQUE (skill_name)
);

CREATE TABLE STUDENT_SKILL (
    student_id INT NOT NULL,
    skill_id INT NOT NULL,
    proficiency_level VARCHAR(30) NOT NULL,

    CONSTRAINT PK_STUDENT_SKILL
        PRIMARY KEY (student_id, skill_id),

    -- Var olmayan öğrenciye beceri kaydı bağlanmasını önler.
    CONSTRAINT FK_STUDENT_SKILL_STUDENT FOREIGN KEY (student_id)
        REFERENCES STUDENT(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Beceri kaydı silinerek öğrencinin beceri bağlantısı kopmasın.
    CONSTRAINT FK_STUDENT_SKILL_SKILL FOREIGN KEY (skill_id)
        REFERENCES SKILL(skill_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE PROJECT_PROPOSAL (
    proposal_id INT NOT NULL,
    term_id INT NOT NULL,
    proposed_by_user_id INT NOT NULL,
    company_id INT NULL,
    approved_by_faculty_id INT NULL,
    status VARCHAR(30) NOT NULL,
    approved_at DATETIME NULL,
    created_at DATETIME NOT NULL,

    CONSTRAINT PK_PROJECT_PROPOSAL PRIMARY KEY (proposal_id),
    CONSTRAINT CK_PROJECT_PROPOSAL_status
        CHECK (status IN (
            'Pending Review',
            'Revisions Requested',
            'Approved',
            'Rejected'
        )),

    -- Teklifin akademik dönem kaydını korur.
    CONSTRAINT FK_PROJECT_PROPOSAL_TERM FOREIGN KEY (term_id)
        REFERENCES ACADEMIC_TERM(term_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Teklifi oluşturan kullanıcının kaydını korur.
    CONSTRAINT FK_PROJECT_PROPOSAL_USER FOREIGN KEY (proposed_by_user_id)
        REFERENCES [USER](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Sponsor şirket silinerek teklif kaydının bağlantısı kopmasın.
    CONSTRAINT FK_PROJECT_PROPOSAL_COMPANY FOREIGN KEY (company_id)
        REFERENCES COMPANY(company_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Onay veren öğretim üyesinin kaydını korur.
    CONSTRAINT FK_PROJECT_PROPOSAL_APPROVER FOREIGN KEY (approved_by_faculty_id)
        REFERENCES FACULTY(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE PROPOSAL_VERSION (
    proposal_id INT NOT NULL,
    version_no INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    abstract VARCHAR(MAX) NOT NULL,
    problem_statement VARCHAR(MAX) NOT NULL,
    expected_deliverables VARCHAR(MAX) NOT NULL,
    budget DECIMAL(10,2) NOT NULL,
    nda_required BIT NOT NULL,
    ip_retained BIT NOT NULL,
    open_source BIT NOT NULL,
    revision_note VARCHAR(MAX) NULL,
    submitted_at DATETIME NOT NULL,

    CONSTRAINT PK_PROPOSAL_VERSION
        PRIMARY KEY (proposal_id, version_no),
    CONSTRAINT CK_PROPOSAL_VERSION_version
        CHECK (version_no >= 1),
    CONSTRAINT CK_PROPOSAL_VERSION_budget
        CHECK (budget >= 0),

    -- Teklif sürümünü, var olan ana teklif kaydına bağlar.
    CONSTRAINT FK_PROPOSAL_VERSION_PROPOSAL FOREIGN KEY (proposal_id)
        REFERENCES PROJECT_PROPOSAL(proposal_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE PROPOSAL_REQUIREMENT (
    proposal_id INT NOT NULL,
    version_no INT NOT NULL,
    requirement_no INT NOT NULL,
    skill_id INT NULL,
    requirement_type VARCHAR(30) NOT NULL,
    description VARCHAR(MAX) NOT NULL,

    CONSTRAINT PK_PROPOSAL_REQUIREMENT
        PRIMARY KEY (proposal_id, version_no, requirement_no),

    CONSTRAINT CK_PROPOSAL_REQUIREMENT_type
        CHECK (requirement_type IN (
            'Required Skill',
            'Preferred Skill',
            'Hardware',
            'Software License'
        )),

    -- Beceri türündeki gereksinimlerin beceri kaydı olmalı;
    -- donanım ve lisans satırlarında skill_id boş kalmalı.
    CONSTRAINT CK_PROPOSAL_REQUIREMENT_skill
        CHECK (
            (requirement_type IN ('Required Skill', 'Preferred Skill')
                AND skill_id IS NOT NULL)
            OR
            (requirement_type IN ('Hardware', 'Software License')
                AND skill_id IS NULL)
        ),

    -- Gereksinimi ilgili teklif sürümüne bağlar.
    CONSTRAINT FK_PROPOSAL_REQUIREMENT_VERSION
        FOREIGN KEY (proposal_id, version_no)
        REFERENCES PROPOSAL_VERSION(proposal_id, version_no)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Beceri gereksinimini beceri sözlüğüne bağlar.
    CONSTRAINT FK_PROPOSAL_REQUIREMENT_SKILL
        FOREIGN KEY (skill_id)
        REFERENCES SKILL(skill_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE PROPOSAL_REVIEW (
    proposal_id INT NOT NULL,
    version_no INT NOT NULL,
    reviewer_id INT NOT NULL,
    assigned_at DATETIME NOT NULL,
    technical_depth_score INT NULL,
    feasibility_score INT NULL,
    educational_value_score INT NULL,
    recommendation VARCHAR(30) NULL,
    feedback VARCHAR(MAX) NULL,
    reviewed_at DATETIME NULL,

    CONSTRAINT PK_PROPOSAL_REVIEW
        PRIMARY KEY (proposal_id, version_no, reviewer_id),

    CONSTRAINT CK_PROPOSAL_REVIEW_technical_score
        CHECK (technical_depth_score IS NULL
            OR technical_depth_score BETWEEN 0 AND 100),
    CONSTRAINT CK_PROPOSAL_REVIEW_feasibility_score
        CHECK (feasibility_score IS NULL
            OR feasibility_score BETWEEN 0 AND 100),
    CONSTRAINT CK_PROPOSAL_REVIEW_education_score
        CHECK (educational_value_score IS NULL
            OR educational_value_score BETWEEN 0 AND 100),
    CONSTRAINT CK_PROPOSAL_REVIEW_recommendation
        CHECK (recommendation IS NULL OR recommendation IN (
            'Approve', 'Request Revisions', 'Reject'
        )),

    -- İncelemeyi değerlendirilen teklif sürümüne bağlar.
    CONSTRAINT FK_PROPOSAL_REVIEW_VERSION
        FOREIGN KEY (proposal_id, version_no)
        REFERENCES PROPOSAL_VERSION(proposal_id, version_no)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- İncelemeyi yapan kişinin öğretim üyesi kaydı olmasını sağlar.
    CONSTRAINT FK_PROPOSAL_REVIEW_FACULTY
        FOREIGN KEY (reviewer_id)
        REFERENCES FACULTY(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE TEAM (
    team_id INT NOT NULL,
    term_id INT NOT NULL,
    lead_student_id INT NOT NULL,
    team_name VARCHAR(100) NOT NULL,
    team_status VARCHAR(30) NOT NULL,
    created_at DATETIME NOT NULL,

    CONSTRAINT PK_TEAM PRIMARY KEY (team_id),
    CONSTRAINT UQ_TEAM_term_lead
        UNIQUE (term_id, lead_student_id),

    -- Ekibin akademik yıl kaydını korur.
    CONSTRAINT FK_TEAM_TERM FOREIGN KEY (term_id)
        REFERENCES ACADEMIC_TERM(term_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Ekip liderinin o yıl capstone dersine kayıtlı olmasını sağlar.
    CONSTRAINT FK_TEAM_LEAD_ENROLLMENT
        FOREIGN KEY (lead_student_id, term_id)
        REFERENCES STUDENT_ENROLLMENT(student_id, term_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE TEAM_MEMBER (
    team_id INT NOT NULL,
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    member_slot INT NULL,
    team_role VARCHAR(50) NOT NULL,
    invitation_status VARCHAR(30) NOT NULL,
    invited_at DATETIME NULL,
    responded_at DATETIME NULL,
    joined_at DATETIME NULL,
    left_at DATETIME NULL,

    CONSTRAINT PK_TEAM_MEMBER
        PRIMARY KEY (team_id, student_id),

    CONSTRAINT CK_TEAM_MEMBER_slot
        CHECK (member_slot IS NULL OR member_slot BETWEEN 1 AND 5),
    CONSTRAINT CK_TEAM_MEMBER_invitation_status
        CHECK (invitation_status IN ('Pending', 'Accepted', 'Declined')),

    -- Ekip kaydı silinerek üyelik geçmişi sahipsiz kalmasın.
    CONSTRAINT FK_TEAM_MEMBER_TEAM FOREIGN KEY (team_id)
        REFERENCES TEAM(team_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Üyenin o akademik yılda kayıtlı öğrenci olmasını sağlar.
    CONSTRAINT FK_TEAM_MEMBER_ENROLLMENT
        FOREIGN KEY (student_id, term_id)
        REFERENCES STUDENT_ENROLLMENT(student_id, term_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE UNIQUE INDEX UQ_TEAM_MEMBER_team_slot
    ON TEAM_MEMBER(team_id, member_slot)
    WHERE member_slot IS NOT NULL;

CREATE UNIQUE INDEX UQ_TEAM_MEMBER_active_student_term
    ON TEAM_MEMBER(student_id, term_id)
    WHERE invitation_status = 'Accepted' AND left_at IS NULL;
    ALTER TABLE TEAM_MEMBER
ADD CONSTRAINT CK_TEAM_MEMBER_active_slot
CHECK (
    (
        invitation_status = 'Accepted'
        AND left_at IS NULL
        AND member_slot IS NOT NULL
    )
    OR
    (
        (invitation_status <> 'Accepted' OR left_at IS NOT NULL)
        AND member_slot IS NULL
    )
);

CREATE TABLE BID (
    team_id INT NOT NULL,
    proposal_id INT NOT NULL,
    priority_rank INT NOT NULL,
    pitch_statement VARCHAR(MAX) NOT NULL,
    nda_ip_agreed BIT NOT NULL,
    submitted_at DATETIME NULL,
    updated_at DATETIME NULL,

    CONSTRAINT PK_BID
        PRIMARY KEY (team_id, proposal_id),
    CONSTRAINT UQ_BID_team_priority
        UNIQUE (team_id, priority_rank),
    CONSTRAINT CK_BID_priority
        CHECK (priority_rank BETWEEN 1 AND 5),
    CONSTRAINT CK_BID_nda_agreed
        CHECK (nda_ip_agreed = 1),

    -- Başvuruyu var olan ekibe bağlar.
    CONSTRAINT FK_BID_TEAM FOREIGN KEY (team_id)
        REFERENCES TEAM(team_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Başvuruyu var olan projeye bağlar.
    CONSTRAINT FK_BID_PROPOSAL FOREIGN KEY (proposal_id)
        REFERENCES PROJECT_PROPOSAL(proposal_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE PROJECT_ALLOCATION (
    allocation_id INT NOT NULL,
    proposal_id INT NOT NULL,
    team_id INT NOT NULL,
    advisor_id INT NULL,
    confirmed_by_faculty_id INT NULL,
    assignment_method VARCHAR(30) NOT NULL,
    allocation_status VARCHAR(30) NOT NULL,
    suggested_at DATETIME NULL,
    allocated_at DATETIME NULL,
    override_reason VARCHAR(MAX) NULL,
    ended_at DATETIME NULL,

    CONSTRAINT PK_PROJECT_ALLOCATION PRIMARY KEY (allocation_id),
    CONSTRAINT UQ_PROJECT_ALLOCATION_proposal UNIQUE (proposal_id),
    CONSTRAINT UQ_PROJECT_ALLOCATION_team UNIQUE (team_id),
    CONSTRAINT CK_PROJECT_ALLOCATION_method
        CHECK (assignment_method IN ('Algorithm', 'Manual')),
    CONSTRAINT CK_PROJECT_ALLOCATION_status
        CHECK (allocation_status IN ('Suggested', 'Confirmed', 'Active', 'Ended')),

    -- Atamayı mevcut projeye bağlar.
    CONSTRAINT FK_PROJECT_ALLOCATION_PROPOSAL FOREIGN KEY (proposal_id)
        REFERENCES PROJECT_PROPOSAL(proposal_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Atamayı mevcut ekibe bağlar.
    CONSTRAINT FK_PROJECT_ALLOCATION_TEAM FOREIGN KEY (team_id)
        REFERENCES TEAM(team_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Danışmanın öğretim üyesi kaydını korur.
    CONSTRAINT FK_PROJECT_ALLOCATION_ADVISOR FOREIGN KEY (advisor_id)
        REFERENCES FACULTY(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Atamayı onaylayan öğretim üyesinin kaydını korur.
    CONSTRAINT FK_PROJECT_ALLOCATION_CONFIRMER
        FOREIGN KEY (confirmed_by_faculty_id)
        REFERENCES FACULTY(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE PROJECT_LIAISON (
    allocation_id INT NOT NULL,
    liaison_id INT NOT NULL,
    liaison_role VARCHAR(50) NOT NULL,

    CONSTRAINT PK_PROJECT_LIAISON
        PRIMARY KEY (allocation_id, liaison_id),

    -- İlişki kaydının proje ataması silinince kaybolmasını önler.
    CONSTRAINT FK_PROJECT_LIAISON_ALLOCATION
        FOREIGN KEY (allocation_id)
        REFERENCES PROJECT_ALLOCATION(allocation_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Projeye bağlanan kişinin liaison kaydı olmasını sağlar.
    CONSTRAINT FK_PROJECT_LIAISON_LIAISON
        FOREIGN KEY (liaison_id)
        REFERENCES LIAISON(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE MILESTONE (
    milestone_id INT NOT NULL,
    term_id INT NOT NULL,
    milestone_no INT NOT NULL,
    semester VARCHAR(50) NULL,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(MAX) NULL,
    open_date DATE NOT NULL,
    deadline DATETIME NOT NULL,
    late_penalty_per_day DECIMAL(5,2) NOT NULL,
    weight_percent DECIMAL(5,2) NOT NULL,
    faculty_weight DECIMAL(5,2) NOT NULL,
    industry_weight DECIMAL(5,2) NOT NULL,

    CONSTRAINT PK_MILESTONE PRIMARY KEY (milestone_id),
    CONSTRAINT UQ_MILESTONE_term_no UNIQUE (term_id, milestone_no),
    CONSTRAINT CK_MILESTONE_dates CHECK (open_date < deadline),
    CONSTRAINT CK_MILESTONE_late_penalty
        CHECK (late_penalty_per_day BETWEEN 0 AND 100),
    CONSTRAINT CK_MILESTONE_weight
        CHECK (weight_percent BETWEEN 0 AND 100),
    CONSTRAINT CK_MILESTONE_faculty_weight
        CHECK (faculty_weight BETWEEN 0 AND 100),
    CONSTRAINT CK_MILESTONE_industry_weight
        CHECK (industry_weight BETWEEN 0 AND 100),
    CONSTRAINT CK_MILESTONE_evaluator_weights
        CHECK (faculty_weight + industry_weight = 100),

    -- Milestone kaydının ait olduğu akademik yılı korur.
    CONSTRAINT FK_MILESTONE_TERM FOREIGN KEY (term_id)
        REFERENCES ACADEMIC_TERM(term_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE RUBRIC_CRITERION (
    milestone_id INT NOT NULL,
    criterion_no INT NOT NULL,
    criterion_name VARCHAR(100) NOT NULL,
    description VARCHAR(MAX) NULL,
    max_points DECIMAL(5,2) NOT NULL,
    weight_percent DECIMAL(5,2) NOT NULL,
    evaluator_type VARCHAR(30) NOT NULL,

    CONSTRAINT PK_RUBRIC_CRITERION
        PRIMARY KEY (milestone_id, criterion_no),
    CONSTRAINT CK_RUBRIC_CRITERION_max_points
        CHECK (max_points > 0),
    CONSTRAINT CK_RUBRIC_CRITERION_weight
        CHECK (weight_percent BETWEEN 0 AND 100),
    CONSTRAINT CK_RUBRIC_CRITERION_evaluator
        CHECK (evaluator_type IN ('Faculty', 'Industry')),

    -- Kriterin bağlı olduğu milestone’ı korur.
    CONSTRAINT FK_RUBRIC_CRITERION_MILESTONE
        FOREIGN KEY (milestone_id)
        REFERENCES MILESTONE(milestone_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE SUBMISSION (
    submission_id INT NOT NULL,
    team_id INT NOT NULL,
    milestone_id INT NOT NULL,
    uploaded_by_student_id INT NOT NULL,
    version_no INT NOT NULL,
    submitted_at DATETIME NOT NULL,

    CONSTRAINT PK_SUBMISSION PRIMARY KEY (submission_id),
    CONSTRAINT UQ_SUBMISSION_team_milestone_version
        UNIQUE (team_id, milestone_id, version_no),
    CONSTRAINT CK_SUBMISSION_version
        CHECK (version_no >= 1),

    -- Teslimi yapan ekibin kaydını korur.
    CONSTRAINT FK_SUBMISSION_TEAM FOREIGN KEY (team_id)
        REFERENCES TEAM(team_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Teslimi ilgili milestone’a bağlar.
    CONSTRAINT FK_SUBMISSION_MILESTONE FOREIGN KEY (milestone_id)
        REFERENCES MILESTONE(milestone_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Yükleyen öğrencinin bu ekipte bir üyelik kaydı olmasını sağlar.
    CONSTRAINT FK_SUBMISSION_UPLOADER
        FOREIGN KEY (team_id, uploaded_by_student_id)
        REFERENCES TEAM_MEMBER(team_id, student_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE SUBMISSION_COMPONENT (
    submission_id INT NOT NULL,
    component_no INT NOT NULL,
    component_type VARCHAR(50) NOT NULL,
    file_name VARCHAR(100) NULL,
    url_or_path VARCHAR(255) NOT NULL,
    uploaded_at DATETIME NOT NULL,

    CONSTRAINT PK_SUBMISSION_COMPONENT
        PRIMARY KEY (submission_id, component_no),
    CONSTRAINT CK_SUBMISSION_COMPONENT_type
        CHECK (component_type IN ('Repository', 'Video', 'Document')),

    -- Bileşeni ait olduğu teslim kaydına bağlar.
    CONSTRAINT FK_SUBMISSION_COMPONENT_SUBMISSION
        FOREIGN KEY (submission_id)
        REFERENCES SUBMISSION(submission_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE EVALUATION (
    evaluation_id INT NOT NULL,
    submission_id INT NOT NULL,
    evaluator_id INT NOT NULL,
    evaluator_type VARCHAR(30) NOT NULL,
    overall_comment VARCHAR(MAX) NULL,
    risk_flag VARCHAR(20) NULL,
    risk_note VARCHAR(MAX) NULL,
    evaluated_at DATETIME NOT NULL,

    CONSTRAINT PK_EVALUATION PRIMARY KEY (evaluation_id),
    CONSTRAINT UQ_EVALUATION_submission_evaluator
        UNIQUE (submission_id, evaluator_id),
    CONSTRAINT CK_EVALUATION_evaluator_type
        CHECK (evaluator_type IN ('Faculty', 'Industry')),
    CONSTRAINT CK_EVALUATION_risk_flag
        CHECK (risk_flag IS NULL OR risk_flag IN ('Green', 'Yellow', 'Red')),

    -- Değerlendirmeyi ait olduğu teslim kaydına bağlar.
    CONSTRAINT FK_EVALUATION_SUBMISSION FOREIGN KEY (submission_id)
        REFERENCES SUBMISSION(submission_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Değerlendiriciyi ortak kullanıcı kaydına bağlar.
    CONSTRAINT FK_EVALUATION_USER FOREIGN KEY (evaluator_id)
        REFERENCES [USER](user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE EVALUATION_SCORE (
    evaluation_id INT NOT NULL,
    criterion_no INT NOT NULL,
    milestone_id INT NOT NULL,
    score DECIMAL(5,2) NOT NULL,
    feedback VARCHAR(MAX) NULL,

    CONSTRAINT PK_EVALUATION_SCORE
        PRIMARY KEY (evaluation_id, criterion_no),
    CONSTRAINT CK_EVALUATION_SCORE_nonnegative
        CHECK (score >= 0),

    -- Puanı ait olduğu değerlendirme kaydına bağlar.
    CONSTRAINT FK_EVALUATION_SCORE_EVALUATION
        FOREIGN KEY (evaluation_id)
        REFERENCES EVALUATION(evaluation_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Puanlanan kriteri ilgili milestone rubriğine bağlar.
    CONSTRAINT FK_EVALUATION_SCORE_CRITERION
        FOREIGN KEY (milestone_id, criterion_no)
        REFERENCES RUBRIC_CRITERION(milestone_id, criterion_no)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE PEER_ADJUSTMENT (
    evaluation_id INT NOT NULL,
    student_id INT NOT NULL,
    multiplier DECIMAL(3,2) NOT NULL,
    individual_feedback VARCHAR(MAX) NULL,

    CONSTRAINT PK_PEER_ADJUSTMENT
        PRIMARY KEY (evaluation_id, student_id),
    CONSTRAINT CK_PEER_ADJUSTMENT_multiplier
        CHECK (multiplier >= 0),

    -- Değerlendirme silinerek bireysel katkı kaydı kopmasın.
    CONSTRAINT FK_PEER_ADJUSTMENT_EVALUATION
        FOREIGN KEY (evaluation_id)
        REFERENCES EVALUATION(evaluation_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,

    -- Katkısı değerlendirilen öğrencinin kaydını korur.
    CONSTRAINT FK_PEER_ADJUSTMENT_STUDENT
        FOREIGN KEY (student_id)
        REFERENCES STUDENT(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
GO
CREATE TRIGGER TR_TEAM_MEMBER_TERM_MATCH
ON TEAM_MEMBER
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN TEAM AS t
            ON t.team_id = i.team_id
        WHERE t.term_id <> i.term_id
    )
    BEGIN
        ;THROW 51001, 'TEAM_MEMBER term must match TEAM term.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN STUDENT_ENROLLMENT AS se
            ON se.student_id = i.student_id
            AND se.term_id = i.term_id
        WHERE i.invitation_status = 'Accepted'
            AND i.left_at IS NULL
            AND se.enrollment_status <> 'Active'
    )
    BEGIN
        ;THROW 51025, 'An active team member must have active enrollment for the same academic term.', 1;
    END;
END;
GO
CREATE TRIGGER TR_EVALUATION_SCORE_VALIDATE
ON EVALUATION_SCORE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS es
        INNER JOIN EVALUATION AS e
            ON e.evaluation_id = es.evaluation_id
        INNER JOIN SUBMISSION AS s
            ON s.submission_id = e.submission_id
        INNER JOIN RUBRIC_CRITERION AS rc
            ON rc.milestone_id = es.milestone_id
            AND rc.criterion_no = es.criterion_no
        WHERE es.milestone_id <> s.milestone_id
            OR es.score > rc.max_points
            OR e.evaluator_type <> rc.evaluator_type
    )
    BEGIN
        ;THROW 51002, 'Evaluation score does not match its submission milestone, evaluator type, or criterion maximum.', 1;
    END
END;
GO
CREATE TRIGGER TR_EVALUATION_EVALUATOR_VALIDATE
ON EVALUATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN [USER] AS u
            ON u.user_id = i.evaluator_id
        INNER JOIN SUBMISSION AS s
            ON s.submission_id = i.submission_id
        LEFT JOIN PROJECT_ALLOCATION AS pa
            ON pa.team_id = s.team_id
        LEFT JOIN PROJECT_PROPOSAL AS p
            ON p.proposal_id = pa.proposal_id
        LEFT JOIN FACULTY AS f
            ON f.user_id = i.evaluator_id
        LEFT JOIN LIAISON AS l
            ON l.user_id = i.evaluator_id
        WHERE pa.allocation_id IS NULL
            OR pa.allocation_status <> 'Active'
            OR (
                i.evaluator_type = 'Faculty'
                AND (
                    u.user_role <> 'Faculty'
                    OR f.user_id IS NULL
                    OR pa.advisor_id IS NULL
                    OR pa.advisor_id <> i.evaluator_id
                )
            )
            OR (
                i.evaluator_type = 'Industry'
                AND (
                    u.user_role <> 'Liaison'
                    OR l.user_id IS NULL
                    OR p.company_id IS NULL
                    OR NOT EXISTS (
                        SELECT 1
                        FROM PROJECT_LIAISON AS pl
                        WHERE pl.allocation_id = pa.allocation_id
                            AND pl.liaison_id = i.evaluator_id
                    )
                )
            )
    )
    BEGIN
        ;THROW 51003, 'Evaluator must have the correct role and belong to the active project workspace.', 1;
    END
END;
GO
CREATE TRIGGER TR_PROJECT_LIAISON_COMPANY_MATCH
ON PROJECT_LIAISON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS pl
        INNER JOIN PROJECT_ALLOCATION AS pa
            ON pa.allocation_id = pl.allocation_id
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = pa.proposal_id
        INNER JOIN LIAISON AS l
            ON l.user_id = pl.liaison_id
        WHERE pp.company_id IS NULL
            OR l.company_id <> pp.company_id
    )
    BEGIN
        ;THROW 51004, 'Project liaison must belong to the proposal sponsor company.', 1;
    END
END;
GO
CREATE TRIGGER TR_PROJECT_ALLOCATION_VALIDATE
ON PROJECT_ALLOCATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = i.proposal_id
        INNER JOIN TEAM AS t
            ON t.team_id = i.team_id
        WHERE pp.status <> 'Approved'
            OR pp.term_id <> t.term_id
    )
    BEGIN
        ;THROW 51005, 'Allocation requires an approved proposal and a team from the same academic term.', 1;
    END
END;
GO
CREATE TRIGGER TR_ALLOCATION_COORDINATOR_VALIDATE
ON PROJECT_ALLOCATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        LEFT JOIN FACULTY AS f
            ON f.user_id = i.confirmed_by_faculty_id
        WHERE (
                i.confirmed_by_faculty_id IS NOT NULL
                AND (f.user_id IS NULL OR f.is_coordinator <> 1)
            )
            OR (
                i.allocation_status IN ('Confirmed', 'Active', 'Ended')
                AND (
                    i.confirmed_by_faculty_id IS NULL
                    OR i.allocated_at IS NULL
                )
            )
    )
    BEGIN
        ;THROW 51006, 'Allocation confirmation requires a coordinator and an allocation timestamp.', 1;
    END
END;
GO
CREATE TRIGGER TR_PROPOSAL_APPROVAL_VALIDATE
ON PROJECT_PROPOSAL
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        LEFT JOIN FACULTY AS f
            ON f.user_id = i.approved_by_faculty_id
        WHERE (
                i.approved_by_faculty_id IS NOT NULL
                AND (f.user_id IS NULL OR f.is_coordinator <> 1)
            )
            OR (
                i.status = 'Approved'
                AND (
                    i.approved_by_faculty_id IS NULL
                    OR i.approved_at IS NULL
                )
            )
    )
    BEGIN
        ;THROW 51007, 'Only a coordinator can approve a proposal, and approval details are required.', 1;
    END
END;
GO
CREATE TRIGGER TR_PROPOSAL_REVIEW_REQUIREMENTS
ON PROJECT_PROPOSAL
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.status = 'Approved'
            AND (
                NOT EXISTS (
                    SELECT 1
                    FROM PROPOSAL_VERSION AS pv
                    WHERE pv.proposal_id = i.proposal_id
                )
                OR (
                    SELECT COUNT(DISTINCT pr.reviewer_id)
                    FROM PROPOSAL_REVIEW AS pr
                    WHERE pr.proposal_id = i.proposal_id
                        AND pr.version_no = (
                            SELECT MAX(pv.version_no)
                            FROM PROPOSAL_VERSION AS pv
                            WHERE pv.proposal_id = i.proposal_id
                        )
                        AND pr.technical_depth_score IS NOT NULL
                        AND pr.feasibility_score IS NOT NULL
                        AND pr.educational_value_score IS NOT NULL
                        AND pr.recommendation IS NOT NULL
                        AND pr.feedback IS NOT NULL
                        AND LEN(LTRIM(RTRIM(pr.feedback))) > 0
                        AND pr.reviewed_at IS NOT NULL
                ) < 2
            )
    )
    BEGIN
        ;THROW 51008, 'A proposal needs a version and two completed reviews of its latest version before approval.', 1;
    END
END;
GO
CREATE TRIGGER TR_PROPOSAL_REVIEW_VALIDATE
ON PROPOSAL_REVIEW
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN FACULTY AS f
            ON f.user_id = i.reviewer_id
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = i.proposal_id
        WHERE f.can_review <> 1
            OR pp.proposed_by_user_id = i.reviewer_id
            OR (
                i.reviewed_at IS NOT NULL
                AND (
                    i.technical_depth_score IS NULL
                    OR i.feasibility_score IS NULL
                    OR i.educational_value_score IS NULL
                    OR i.recommendation IS NULL
                    OR i.feedback IS NULL
                    OR LEN(LTRIM(RTRIM(i.feedback))) = 0
                )
            )
    )
    BEGIN
        ;THROW 51009, 'Reviewer must be authorized, cannot review their own proposal, and must complete all review fields.', 1;
    END
END;
GO
CREATE TRIGGER TR_BID_TEAM_SIZE_VALIDATE
ON BID
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE (
                SELECT COUNT(*)
                FROM TEAM_MEMBER AS tm
                WHERE tm.team_id = i.team_id
                    AND tm.invitation_status = 'Accepted'
                    AND tm.left_at IS NULL
            ) < 3
            OR NOT EXISTS (
                SELECT 1
                FROM TEAM AS t
                INNER JOIN TEAM_MEMBER AS tm
                    ON tm.team_id = t.team_id
                    AND tm.student_id = t.lead_student_id
                WHERE t.team_id = i.team_id
                    AND tm.invitation_status = 'Accepted'
                    AND tm.left_at IS NULL
            )
    )
    BEGIN
        ;THROW 51010, 'A team needs at least three active members, including its active lead, before bidding.', 1;
    END
END;
GO
CREATE TRIGGER TR_BID_PROPOSAL_VALIDATE
ON BID
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN TEAM AS t
            ON t.team_id = i.team_id
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = i.proposal_id
        WHERE pp.status <> 'Approved'
            OR pp.term_id <> t.term_id
    )
    BEGIN
        ;THROW 51011, 'A team can bid only on an approved proposal from its own academic term.', 1;
    END
END;
GO
CREATE TRIGGER TR_ALLOCATION_ACTIVE_VALIDATE
ON PROJECT_ALLOCATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = i.proposal_id
        LEFT JOIN FACULTY AS f
            ON f.user_id = i.advisor_id
        WHERE i.allocation_status = 'Active'
            AND (
                i.advisor_id IS NULL
                OR f.user_id IS NULL
                OR f.can_advise <> 1
                OR (
                    SELECT COUNT(*)
                    FROM PROJECT_ALLOCATION AS pa
                    WHERE pa.advisor_id = i.advisor_id
                        AND pa.allocation_status = 'Active'
                ) > f.advising_capacity
                OR (
                    pp.company_id IS NOT NULL
                    AND NOT EXISTS (
                        SELECT 1
                        FROM PROJECT_LIAISON AS pl
                        WHERE pl.allocation_id = i.allocation_id
                    )
                )
            )
    )
    BEGIN
        ;THROW 51012, 'An active allocation needs an eligible advisor, available capacity, and a liaison for industry projects.', 1;
    END
END;
GO
CREATE TRIGGER TR_MILESTONE_WEIGHTS_VALIDATE
ON MILESTONE
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT a.term_id
        FROM (
            SELECT term_id FROM inserted
            UNION
            SELECT term_id FROM deleted
        ) AS a
        LEFT JOIN MILESTONE AS m
            ON m.term_id = a.term_id
        GROUP BY a.term_id
        HAVING COALESCE(SUM(m.weight_percent), 0) <> 100
    )
    BEGIN
        ;THROW 51013, 'Milestone weights for each academic term must total 100 percent.', 1;
    END
END;
GO
CREATE TRIGGER TR_RUBRIC_WEIGHTS_VALIDATE
ON RUBRIC_CRITERION
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT a.milestone_id, a.evaluator_type
        FROM (
            SELECT milestone_id, evaluator_type FROM inserted
            UNION
            SELECT milestone_id, evaluator_type FROM deleted
        ) AS a
        LEFT JOIN RUBRIC_CRITERION AS rc
            ON rc.milestone_id = a.milestone_id
            AND rc.evaluator_type = a.evaluator_type
        GROUP BY a.milestone_id, a.evaluator_type
        HAVING COALESCE(SUM(rc.weight_percent), 0) <> 100
    )
    BEGIN
        ;THROW 51014, 'Rubric criterion weights must total 100 percent for each milestone and evaluator type.', 1;
    END
END;
GO
CREATE TRIGGER TR_SUBMISSION_VALIDATE
ON SUBMISSION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN TEAM AS t
            ON t.team_id = i.team_id
        INNER JOIN MILESTONE AS m
            ON m.milestone_id = i.milestone_id
        INNER JOIN TEAM_MEMBER AS tm
            ON tm.team_id = i.team_id
            AND tm.student_id = i.uploaded_by_student_id
        LEFT JOIN PROJECT_ALLOCATION AS pa
            ON pa.team_id = i.team_id
            AND pa.allocation_status = 'Active'
        WHERE t.term_id <> m.term_id
            OR i.submitted_at < m.open_date
            OR pa.allocation_id IS NULL
            OR tm.invitation_status <> 'Accepted'
            OR tm.joined_at IS NULL
            OR tm.joined_at > i.submitted_at
            OR (
                tm.left_at IS NOT NULL
                AND tm.left_at < i.submitted_at
            )
    )
    BEGIN
        ;THROW 51015, 'Submission must match the team term and active allocation, and the uploader must be an active team member.', 1;
    END
END;
GO
CREATE TRIGGER TR_PROPOSAL_SUBMITTER_VALIDATE
ON PROJECT_PROPOSAL
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN [USER] AS u
            ON u.user_id = i.proposed_by_user_id
        INNER JOIN ACADEMIC_TERM AS at
            ON at.term_id = i.term_id
        LEFT JOIN LIAISON AS l
            ON l.user_id = i.proposed_by_user_id
        WHERE u.user_role NOT IN ('Faculty', 'Liaison')
            OR CAST(i.created_at AS DATE) > at.proposal_deadline
            OR (
                u.user_role = 'Faculty'
                AND i.company_id IS NOT NULL
            )
            OR (
                u.user_role = 'Liaison'
                AND (
                    l.user_id IS NULL
                    OR i.company_id IS NULL
                    OR l.company_id <> i.company_id
                )
            )
    )
    BEGIN
        ;THROW 51016, 'Proposal submitter, sponsor company, or proposal deadline is invalid.', 1;
    END
END;
GO
CREATE TRIGGER TR_EVALUATION_COMPONENT_REQUIRED
ON EVALUATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE NOT EXISTS (
            SELECT 1
            FROM SUBMISSION_COMPONENT AS sc
            WHERE sc.submission_id = i.submission_id
        )
    )
    BEGIN
        ;THROW 51017, 'A submission must have at least one component before it can be evaluated.', 1;
    END
END;
GO
CREATE TRIGGER TR_ALLOCATION_AFTER_BID_DEADLINE
ON PROJECT_ALLOCATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = i.proposal_id
        INNER JOIN ACADEMIC_TERM AS at
            ON at.term_id = pp.term_id
        WHERE (i.suggested_at IS NULL AND i.allocated_at IS NULL)
            OR (i.suggested_at IS NOT NULL AND i.suggested_at < at.bid_deadline)
            OR (i.allocated_at IS NOT NULL AND i.allocated_at < at.bid_deadline)
    )
    BEGIN
        ;THROW 51018, 'Project allocation must occur after the bidding deadline.', 1;
    END
END;
GO
CREATE TRIGGER TR_BID_COUNT_VALIDATE
ON BID
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT a.team_id
        FROM (
            SELECT team_id FROM inserted
            UNION
            SELECT team_id FROM deleted
        ) AS a
        LEFT JOIN BID AS b
            ON b.team_id = a.team_id
        GROUP BY a.team_id
        HAVING COUNT(b.proposal_id) < 3
            OR COUNT(b.proposal_id) > 5
    )
    BEGIN
        ;THROW 51019, 'Each team must have between three and five bids.', 1;
    END
END;
GO
CREATE TRIGGER TR_BID_DEADLINE_VALIDATE
ON BID
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRY_CONVERT(BIT, SESSION_CONTEXT(N'CPIM_SEED_MODE')) = 1
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM (
            SELECT team_id FROM inserted
            UNION
            SELECT team_id FROM deleted
        ) AS affected
        INNER JOIN TEAM AS t
            ON t.team_id = affected.team_id
        INNER JOIN ACADEMIC_TERM AS at
            ON at.term_id = t.term_id
        WHERE GETDATE() > at.bid_deadline
    )
    BEGIN
        ;THROW 51020, 'Bids cannot be created, changed, or deleted after the bidding deadline.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN TEAM AS t
            ON t.team_id = i.team_id
        INNER JOIN ACADEMIC_TERM AS at
            ON at.term_id = t.term_id
        WHERE (i.submitted_at IS NOT NULL AND i.submitted_at > at.bid_deadline)
            OR (i.updated_at IS NOT NULL AND i.updated_at > at.bid_deadline)
    )
    BEGIN
        ;THROW 51020, 'Bid timestamps cannot be later than the bidding deadline.', 1;
    END;
END;
GO
CREATE TRIGGER TR_EVALUATION_SCORE_FEEDBACK
ON EVALUATION_SCORE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.feedback IS NULL
            OR LEN(LTRIM(RTRIM(i.feedback))) = 0
    )
    BEGIN
        ;THROW 51021, 'Each evaluation score must include written feedback.', 1;
    END
END;
GO
CREATE TRIGGER TR_EVALUATION_COMMENT_REQUIRED
ON EVALUATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.overall_comment IS NULL
            OR LEN(LTRIM(RTRIM(i.overall_comment))) = 0
    )
    BEGIN
        ;THROW 51022, 'Each evaluation must include an overall comment.', 1;
    END
END;
GO
CREATE TRIGGER TR_PEER_ADJUSTMENT_MEMBER_VALIDATE
ON PEER_ADJUSTMENT
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN EVALUATION AS e
            ON e.evaluation_id = i.evaluation_id
        INNER JOIN SUBMISSION AS s
            ON s.submission_id = e.submission_id
        LEFT JOIN TEAM_MEMBER AS tm
            ON tm.team_id = s.team_id
            AND tm.student_id = i.student_id
        WHERE tm.student_id IS NULL
            OR tm.invitation_status <> 'Accepted'
            OR tm.joined_at IS NULL
            OR tm.joined_at > s.submitted_at
            OR (
                tm.left_at IS NOT NULL
                AND tm.left_at < s.submitted_at
            )
    )
    BEGIN
        ;THROW 51023, 'Peer adjustments can only be given to active team members at submission time.', 1;
    END
END;
GO
CREATE TRIGGER TR_PEER_ADJUSTMENT_COUNT_VALIDATE
ON PEER_ADJUSTMENT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT a.evaluation_id
        FROM (
            SELECT evaluation_id FROM inserted
            UNION
            SELECT evaluation_id FROM deleted
        ) AS a
        INNER JOIN EVALUATION AS e
            ON e.evaluation_id = a.evaluation_id
        INNER JOIN SUBMISSION AS s
            ON s.submission_id = e.submission_id
        OUTER APPLY (
            SELECT COUNT(*) AS expected_count
            FROM TEAM_MEMBER AS tm
            WHERE tm.team_id = s.team_id
                AND tm.invitation_status = 'Accepted'
                AND tm.joined_at IS NOT NULL
                AND tm.joined_at <= s.submitted_at
                AND (
                    tm.left_at IS NULL
                    OR tm.left_at >= s.submitted_at
                )
        ) AS expected_members
        LEFT JOIN PEER_ADJUSTMENT AS pa
            ON pa.evaluation_id = a.evaluation_id
        GROUP BY a.evaluation_id, expected_members.expected_count
        HAVING COUNT(pa.student_id) <> expected_members.expected_count
    )
    BEGIN
        ;THROW 51024, 'Each evaluation needs one peer adjustment for every active team member at submission time.', 1;
    END
END;
GO
CREATE TRIGGER TR_STUDENT_ROLE_MATCH
ON STUDENT
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN [USER] AS u
            ON u.user_id = i.user_id
        WHERE u.user_role <> 'Student'
            OR EXISTS (
                SELECT 1
                FROM FACULTY AS f
                WHERE f.user_id = i.user_id
            )
            OR EXISTS (
                SELECT 1
                FROM LIAISON AS l
                WHERE l.user_id = i.user_id
            )
    )
    BEGIN
        ;THROW 51026, 'A student subtype row must belong to a Student user with no other subtype.', 1;
    END
END;
GO
CREATE TRIGGER TR_FACULTY_ROLE_MATCH
ON FACULTY
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN [USER] AS u
            ON u.user_id = i.user_id
        WHERE u.user_role <> 'Faculty'
            OR EXISTS (
                SELECT 1
                FROM STUDENT AS s
                WHERE s.user_id = i.user_id
            )
            OR EXISTS (
                SELECT 1
                FROM LIAISON AS l
                WHERE l.user_id = i.user_id
            )
    )
    BEGIN
        ;THROW 51027, 'A faculty subtype row must belong to a Faculty user with no other subtype.', 1;
    END
END;
GO
CREATE TRIGGER TR_LIAISON_ROLE_MATCH
ON LIAISON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        INNER JOIN [USER] AS u
            ON u.user_id = i.user_id
        WHERE u.user_role <> 'Liaison'
            OR EXISTS (
                SELECT 1
                FROM STUDENT AS s
                WHERE s.user_id = i.user_id
            )
            OR EXISTS (
                SELECT 1
                FROM FACULTY AS f
                WHERE f.user_id = i.user_id
            )
    )
    BEGIN
        ;THROW 51028, 'A liaison subtype row must belong to a Liaison user with no other subtype.', 1;
    END
END;
GO
CREATE TRIGGER TR_USER_ROLE_CHANGE_VALIDATE
ON [USER]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        LEFT JOIN STUDENT AS s
            ON s.user_id = i.user_id
        LEFT JOIN FACULTY AS f
            ON f.user_id = i.user_id
        LEFT JOIN LIAISON AS l
            ON l.user_id = i.user_id
        WHERE (s.user_id IS NOT NULL AND i.user_role <> 'Student')
            OR (f.user_id IS NOT NULL AND i.user_role <> 'Faculty')
            OR (l.user_id IS NOT NULL AND i.user_role <> 'Liaison')
    )
    BEGIN
        ;THROW 51029, 'A user role cannot conflict with the existing subtype row.', 1;
    END
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_ValidateUserSubtypes
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM [USER] AS u
        LEFT JOIN STUDENT AS s
            ON s.user_id = u.user_id
        LEFT JOIN FACULTY AS f
            ON f.user_id = u.user_id
        LEFT JOIN LIAISON AS l
            ON l.user_id = u.user_id
        WHERE
            (
                CASE WHEN s.user_id IS NULL THEN 0 ELSE 1 END
                + CASE WHEN f.user_id IS NULL THEN 0 ELSE 1 END
                + CASE WHEN l.user_id IS NULL THEN 0 ELSE 1 END
            ) <> 1
            OR (u.user_role = 'Student' AND s.user_id IS NULL)
            OR (u.user_role = 'Faculty' AND f.user_id IS NULL)
            OR (u.user_role = 'Liaison' AND l.user_id IS NULL)
    )
    BEGIN
        ;THROW 51030, 'Each user must have exactly one subtype matching the user role.', 1;
    END
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_ValidateEvaluationCompleteness
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM PROJECT_PROPOSAL AS pp
        INNER JOIN ACADEMIC_TERM AS at
            ON at.term_id = pp.term_id
        WHERE NOT EXISTS (
            SELECT 1
            FROM PROPOSAL_VERSION AS pv
            WHERE pv.proposal_id = pp.proposal_id
                AND pv.version_no = 1
        )
        OR EXISTS (
            SELECT 1
            FROM PROPOSAL_VERSION AS pv
            WHERE pv.proposal_id = pp.proposal_id
                AND pv.version_no = 1
                AND CAST(pv.submitted_at AS DATE) > at.proposal_deadline
        )
    )
    BEGIN
        ;THROW 51035, 'Each proposal must have an initial version submitted by the proposal deadline.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM SUBMISSION AS s
        WHERE NOT EXISTS (
            SELECT 1
            FROM SUBMISSION_COMPONENT AS sc
            WHERE sc.submission_id = s.submission_id
        )
    )
    BEGIN
        ;THROW 51036, 'Every submission must contain at least one component.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM EVALUATION AS e
        INNER JOIN SUBMISSION AS s
            ON s.submission_id = e.submission_id
        WHERE NOT EXISTS (
            SELECT 1
            FROM RUBRIC_CRITERION AS rc
            WHERE rc.milestone_id = s.milestone_id
                AND rc.evaluator_type = e.evaluator_type
        )
        OR EXISTS (
            SELECT 1
            FROM RUBRIC_CRITERION AS rc
            WHERE rc.milestone_id = s.milestone_id
                AND rc.evaluator_type = e.evaluator_type
                AND NOT EXISTS (
                    SELECT 1
                    FROM EVALUATION_SCORE AS es
                    WHERE es.evaluation_id = e.evaluation_id
                        AND es.milestone_id = rc.milestone_id
                        AND es.criterion_no = rc.criterion_no
                        AND es.feedback IS NOT NULL
                        AND LEN(LTRIM(RTRIM(es.feedback))) > 0
                )
        )
    )
    BEGIN
        ;THROW 51031, 'Every evaluation must score all applicable rubric criteria and include feedback.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM EVALUATION AS e
        INNER JOIN SUBMISSION AS s
            ON s.submission_id = e.submission_id
        WHERE EXISTS (
            SELECT 1
            FROM TEAM_MEMBER AS tm
            WHERE tm.team_id = s.team_id
                AND tm.invitation_status = 'Accepted'
                AND tm.joined_at IS NOT NULL
                AND tm.joined_at <= s.submitted_at
                AND (
                    tm.left_at IS NULL
                    OR tm.left_at >= s.submitted_at
                )
                AND NOT EXISTS (
                    SELECT 1
                    FROM PEER_ADJUSTMENT AS pa
                    WHERE pa.evaluation_id = e.evaluation_id
                        AND pa.student_id = tm.student_id
                )
        )
        OR EXISTS (
            SELECT 1
            FROM PEER_ADJUSTMENT AS pa
            WHERE pa.evaluation_id = e.evaluation_id
                AND NOT EXISTS (
                    SELECT 1
                    FROM TEAM_MEMBER AS tm
                    WHERE tm.team_id = s.team_id
                        AND tm.student_id = pa.student_id
                        AND tm.invitation_status = 'Accepted'
                        AND tm.joined_at IS NOT NULL
                        AND tm.joined_at <= s.submitted_at
                        AND (
                            tm.left_at IS NULL
                            OR tm.left_at >= s.submitted_at
                        )
                )
        )
    )
    BEGIN
        ;THROW 51032, 'Every evaluation must include one peer adjustment for each active team member at submission time, and no others.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM SUBMISSION AS s
        INNER JOIN PROJECT_ALLOCATION AS pa
            ON pa.team_id = s.team_id
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = pa.proposal_id
        WHERE pp.company_id IS NOT NULL
            AND (
                (
                    SELECT COUNT(*)
                    FROM EVALUATION AS e
                    WHERE e.submission_id = s.submission_id
                        AND e.evaluator_type = 'Faculty'
                ) <> 1
                OR NOT EXISTS (
                    SELECT 1
                    FROM EVALUATION AS e
                    WHERE e.submission_id = s.submission_id
                        AND e.evaluator_type = 'Faculty'
                        AND e.evaluator_id = pa.advisor_id
                )
                OR (
                    SELECT COUNT(*)
                    FROM EVALUATION AS e
                    WHERE e.submission_id = s.submission_id
                        AND e.evaluator_type = 'Industry'
                ) <> 1
                OR NOT EXISTS (
                    SELECT 1
                    FROM EVALUATION AS e
                    INNER JOIN PROJECT_LIAISON AS pl
                        ON pl.allocation_id = pa.allocation_id
                        AND pl.liaison_id = e.evaluator_id
                    WHERE e.submission_id = s.submission_id
                        AND e.evaluator_type = 'Industry'
                )
            )
    )
    BEGIN
        ;THROW 51033, 'Each industry project submission must have exactly one advisor evaluation and one linked liaison evaluation.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM SUBMISSION AS s
        INNER JOIN PROJECT_ALLOCATION AS pa
            ON pa.team_id = s.team_id
        INNER JOIN PROJECT_PROPOSAL AS pp
            ON pp.proposal_id = pa.proposal_id
        WHERE pp.company_id IS NULL
            AND (
                (
                    SELECT COUNT(*)
                    FROM EVALUATION AS e
                    WHERE e.submission_id = s.submission_id
                        AND e.evaluator_type = 'Faculty'
                ) <> 1
                OR NOT EXISTS (
                    SELECT 1
                    FROM EVALUATION AS e
                    WHERE e.submission_id = s.submission_id
                        AND e.evaluator_type = 'Faculty'
                        AND e.evaluator_id = pa.advisor_id
                )
                OR EXISTS (
                    SELECT 1
                    FROM EVALUATION AS e
                    WHERE e.submission_id = s.submission_id
                        AND e.evaluator_type = 'Industry'
                )
            )
    )
    BEGIN
        ;THROW 51034, 'Internal project submissions require exactly one faculty advisor evaluation and no industry evaluation.', 1;
    END;
END;
GO