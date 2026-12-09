
USE ai_freelance_platform;
GO

-- Clients
CREATE TABLE Client (
    client_id           INT IDENTITY(1,1) PRIMARY KEY,
    organization_name   NVARCHAR(150) NOT NULL,
    contact_name        NVARCHAR(100) NOT NULL,
    email               NVARCHAR(150) NOT NULL UNIQUE,
    password_hash       NVARCHAR(255) NOT NULL,
    phone               NVARCHAR(30) NULL,
    industry            NVARCHAR(100) NULL,
    company_size        NVARCHAR(20) NOT NULL DEFAULT 'SME'
        CHECK (company_size IN ('Startup','SME','Enterprise','Individual')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','Suspended','Pending')),
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT chk_client_email CHECK (email LIKE '%@%.%')
);
GO

-- Freelancers
CREATE TABLE Freelancer (
    freelancer_id       INT IDENTITY(1,1) PRIMARY KEY,
    full_name           NVARCHAR(100) NOT NULL,
    email               NVARCHAR(150) NOT NULL UNIQUE,
    password_hash       NVARCHAR(255) NOT NULL,
    phone               NVARCHAR(30) NULL,
    bio                 NVARCHAR(MAX) NULL,
    experience_years    DECIMAL(4,1) NOT NULL DEFAULT 0,
    hourly_rate         DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    location            NVARCHAR(100) NULL,
    availability        NVARCHAR(20) NOT NULL DEFAULT 'Available'
        CHECK (availability IN ('Available','Busy','Not Available')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','Suspended','Pending')),
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT chk_freelancer_email CHECK (email LIKE '%@%.%'),
    CONSTRAINT chk_hourly_rate CHECK (hourly_rate >= 0),
    CONSTRAINT chk_experience CHECK (experience_years >= 0)
);
GO

-- AI Skills
CREATE TABLE AISkill (
    skill_id            INT IDENTITY(1,1) PRIMARY KEY,
    skill_name          NVARCHAR(100) NOT NULL UNIQUE,
    category            NVARCHAR(80) NOT NULL,
    description         NVARCHAR(MAX) NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- AI Services
CREATE TABLE AIService (
    service_id          INT IDENTITY(1,1) PRIMARY KEY,
    service_name        NVARCHAR(120) NOT NULL UNIQUE,
    description         NVARCHAR(MAX) NULL,
    typical_duration_days INT NULL,
    base_price          DECIMAL(12,2) NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Many-to-Many: Freelancer ↔ Skills
CREATE TABLE FreelancerSkill (
    freelancer_id       INT NOT NULL,
    skill_id            INT NOT NULL,
    proficiency         NVARCHAR(20) NOT NULL DEFAULT 'Intermediate'
        CHECK (proficiency IN ('Beginner','Intermediate','Advanced','Expert')),
    years_experience    DECIMAL(4,1) NOT NULL DEFAULT 0,
    PRIMARY KEY (freelancer_id, skill_id),
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES AISkill(skill_id) ON DELETE CASCADE
);
GO

-- Many-to-Many: Freelancer ↔ Services
CREATE TABLE FreelancerService (
    freelancer_id       INT NOT NULL,
    service_id          INT NOT NULL,
    custom_rate         DECIMAL(10,2) NULL,
    PRIMARY KEY (freelancer_id, service_id),
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES AIService(service_id) ON DELETE CASCADE
);
GO

-- Projects
CREATE TABLE Project (
    project_id          INT IDENTITY(1,1) PRIMARY KEY,
    client_id           INT NOT NULL,
    title               NVARCHAR(200) NOT NULL,
    description         NVARCHAR(MAX) NOT NULL,
    budget_min          DECIMAL(12,2) NULL,
    budget_max          DECIMAL(12,2) NULL,
    deadline            DATE NULL,
    status              NVARCHAR(20) NOT NULL DEFAULT 'Open'
        CHECK (status IN ('Open','Under Review','Assigned','In Progress','Completed','Cancelled')),
    priority            NVARCHAR(20) NOT NULL DEFAULT 'Medium'
        CHECK (priority IN ('Low','Medium','High','Urgent')),
    estimated_hours     INT NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (client_id) REFERENCES Client(client_id) ON DELETE CASCADE,
    CONSTRAINT chk_budget CHECK (budget_min IS NULL OR budget_max IS NULL OR budget_min <= budget_max)
);
GO
 

-- Required skills for a project
CREATE TABLE ProjectSkill (
    project_id          INT NOT NULL,
    skill_id            INT NOT NULL,
    importance          NVARCHAR(20) NOT NULL DEFAULT 'Required'
        CHECK (importance IN ('Nice to have','Required','Critical')),
    PRIMARY KEY (project_id, skill_id),
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES AISkill(skill_id) ON DELETE CASCADE
);
GO

-- Proposals
CREATE TABLE Proposal (
    proposal_id         INT IDENTITY(1,1) PRIMARY KEY,
    project_id          INT NOT NULL,
    freelancer_id       INT NOT NULL,
    proposed_amount     DECIMAL(12,2) NOT NULL,
    cover_letter        NVARCHAR(MAX) NULL,
    estimated_days      INT NULL,
    status              NVARCHAR(20) NOT NULL DEFAULT 'Submitted'
        CHECK (status IN ('Submitted','Under Review','Accepted','Rejected','Withdrawn')),
    submitted_at        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    reviewed_at         DATETIME2 NULL,
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    CONSTRAINT chk_proposed_amount CHECK (proposed_amount > 0),
    CONSTRAINT uq_project_freelancer UNIQUE (project_id, freelancer_id)
);
GO

-- Project Assignment
CREATE TABLE Assignment (
    assignment_id       INT IDENTITY(1,1) PRIMARY KEY,
    project_id          INT NOT NULL UNIQUE,          
    freelancer_id       INT NOT NULL,
    proposal_id         INT NULL,
    agreed_amount       DECIMAL(12,2) NOT NULL,
    start_date          DATE NULL,
    expected_end_date   DATE NULL,
    actual_end_date     DATE NULL,
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','On Hold','Completed','Terminated')),
    assigned_at         DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id),
    FOREIGN KEY (proposal_id) REFERENCES Proposal(proposal_id),
    CONSTRAINT chk_agreed_amount CHECK (agreed_amount > 0)
);
GO

-- Payments
CREATE TABLE Payment (
    payment_id          INT IDENTITY(1,1) PRIMARY KEY,
    assignment_id       INT NOT NULL,
    amount              DECIMAL(12,2) NOT NULL,
    payment_date        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    payment_method      NVARCHAR(30) NOT NULL DEFAULT 'Bank Transfer'
        CHECK (payment_method IN ('Bank Transfer','PayPal','Credit Card','Stripe','Other')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending','Completed','Failed','Refunded')),
    transaction_ref     NVARCHAR(100) NULL,
    notes               NVARCHAR(MAX) NULL,
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id) ON DELETE CASCADE,
    CONSTRAINT chk_payment_amount CHECK (amount > 0)
);
GO

-- Reviews
CREATE TABLE Review (
    review_id           INT IDENTITY(1,1) PRIMARY KEY,
    assignment_id       INT NOT NULL,
    reviewer_type       NVARCHAR(20) NOT NULL
        CHECK (reviewer_type IN ('Client','Freelancer')),
    rating              TINYINT NOT NULL,
    comment             NVARCHAR(MAX) NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id) ON DELETE CASCADE,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT uq_assignment_reviewer UNIQUE (assignment_id, reviewer_type)
);
GO

-- Admin 
CREATE TABLE Admin (
    admin_id            INT IDENTITY(1,1) PRIMARY KEY,
    full_name           NVARCHAR(100) NOT NULL,
    email               NVARCHAR(150) NOT NULL UNIQUE,
    password_hash       NVARCHAR(255) NOT NULL,
    role                NVARCHAR(20) NOT NULL DEFAULT 'Admin'
        CHECK (role IN ('Admin','Manager','Support')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','Inactive')),
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO
