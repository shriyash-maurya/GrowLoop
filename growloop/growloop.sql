-- ============================================================
--  GrowLoop Verified Talent Network — Complete Database Schema
--  Host     : localhost
--  User     : root
--  Password : 123
--  Run this file in phpMyAdmin or: mysql -u root -p123 < growloop.sql
-- ============================================================

-- Drop & recreate database
DROP DATABASE IF EXISTS growloop_verified;
CREATE DATABASE growloop_verified
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE growloop_verified;

-- ============================================================
-- 1. USERS (Students + Recruiters + Admin)
-- ============================================================
CREATE TABLE users (
    id                  INT UNSIGNED    AUTO_INCREMENT PRIMARY KEY,
    full_name           VARCHAR(120)    NOT NULL,
    email               VARCHAR(150)    NOT NULL UNIQUE,
    phone               VARCHAR(20),
    password_hash       VARCHAR(255)    NOT NULL,
    role                ENUM('student','recruiter','admin') NOT NULL DEFAULT 'student',
    city                VARCHAR(100),
    profile_photo       VARCHAR(500),
    bio                 TEXT,
    github_url          VARCHAR(500),
    linkedin_url        VARCHAR(500),
    portfolio_url       VARCHAR(500),
    availability        ENUM('available','notice_15','notice_30','unavailable') DEFAULT 'available',
    email_verified      TINYINT(1)      DEFAULT 0,
    is_active           TINYINT(1)      DEFAULT 1,
    last_login          DATETIME,
    created_at          DATETIME        DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email     (email),
    INDEX idx_role      (role)
);

-- Demo users
INSERT INTO users (full_name, email, phone, password_hash, role, city, availability, email_verified) VALUES
('Aryan Kumar',     'aryan@college.edu',   '+91 9876543210', '$2b$12$demohashedpassword1', 'student',   'Varanasi, UP',       'available',   1),
('Priya Sharma',    'priya@email.com',     '+91 9876543211', '$2b$12$demohashedpassword2', 'student',   'Pune, MH',           'available',   1),
('Rahul Mishra',    'rahul@email.com',     '+91 9876543212', '$2b$12$demohashedpassword3', 'student',   'Bangalore, KA',      'notice_15',   1),
('Sneha Patel',     'sneha@email.com',     '+91 9876543213', '$2b$12$demohashedpassword4', 'student',   'Ahmedabad, GJ',      'available',   1),
('Karan Singh',     'karan@email.com',     '+91 9876543214', '$2b$12$demohashedpassword5', 'student',   'Delhi, DL',          'notice_30',   1),
('Meera Joshi',     'meera@email.com',     '+91 9876543215', '$2b$12$demohashedpassword6', 'student',   'Mumbai, MH',         'available',   1),
('Sunita Rao',      'hr@techflow.in',      '+91 9876543220', '$2b$12$demohashedpassword7', 'recruiter', 'Bangalore, KA',      NULL,          1),
('Admin User',      'admin@growloop.com',  '+91 9876543299', '$2b$12$demohashedpassword9', 'admin',     'India',              NULL,          1);

-- ============================================================
-- 2. STUDENT EDUCATION
-- ============================================================
CREATE TABLE student_education (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id         INT UNSIGNED NOT NULL,
    college         VARCHAR(200) NOT NULL,
    degree          VARCHAR(150) NOT NULL,
    branch          VARCHAR(150),
    graduation_year YEAR,
    cgpa            DECIMAL(4,2),
    percentage      DECIMAL(5,2),
    is_current      TINYINT(1) DEFAULT 0,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user (user_id)
);

INSERT INTO student_education (user_id, college, degree, branch, graduation_year, cgpa, is_current) VALUES
(1, 'Banaras Hindu University',    'B.Tech', 'Computer Science',    2025, 8.50, 1),
(2, 'Pune University',             'B.Tech', 'IT',                  2025, 8.80, 1),
(3, 'RV College of Engineering',   'B.E.',   'Computer Science',    2024, 9.10, 0),
(4, 'BITS Pilani',                 'B.E.',   'Computer Science',    2025, 8.20, 1);

-- ============================================================
-- 3. CAREER TRACKS (Master table)
-- ============================================================
CREATE TABLE career_tracks (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    track_key       VARCHAR(60)     NOT NULL UNIQUE,
    track_name      VARCHAR(120)    NOT NULL,
    icon            VARCHAR(10),
    verification_fee DECIMAL(8,2)  NOT NULL,
    refund_amount   DECIMAL(8,2)   NOT NULL,
    platform_retains DECIMAL(8,2)  NOT NULL,
    review_days_min INT            DEFAULT 5,
    review_days_max INT            DEFAULT 7,
    description     TEXT,
    is_active       TINYINT(1)     DEFAULT 1,
    created_at      DATETIME       DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO career_tracks (track_key, track_name, icon, verification_fee, refund_amount, platform_retains, review_days_min, review_days_max) VALUES
('web-developer',       'Web Developer',           '🌐', 99.00,  70.00,  29.00, 5, 7),
('frontend-developer',  'Frontend Developer',      '🎨', 99.00,  70.00,  29.00, 5, 7),
('backend-developer',   'Backend Developer',       '⚙️', 149.00, 112.00, 37.00, 5, 7),
('full-stack-developer','Full Stack Developer',    '🚀', 199.00, 149.00, 50.00, 5, 7),
('python-developer',    'Python Developer',        '🐍', 149.00, 112.00, 37.00, 5, 7),
('cybersecurity-analyst','Cybersecurity Analyst',  '🔐', 249.00, 187.00, 62.00, 7,10),
('data-analyst',        'Data Analyst',            '📊', 199.00, 149.00, 50.00, 5, 7),
('uiux-designer',       'UI/UX Designer',          '✏️', 149.00, 112.00, 37.00, 5, 7);

-- ============================================================
-- 4. VERIFICATION APPLICATIONS
-- ============================================================
CREATE TABLE verification_applications (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id             INT UNSIGNED NOT NULL,
    track_id            INT UNSIGNED NOT NULL,
    status              ENUM(
                          'pending_payment',
                          'payment_done',
                          'under_review',
                          'interview_scheduled',
                          'interview_done',
                          'scoring',
                          'approved',
                          'rejected',
                          'refund_requested',
                          'refund_processed'
                        ) NOT NULL DEFAULT 'pending_payment',
    payment_id          VARCHAR(200),
    payment_amount      DECIMAL(8,2),
    payment_date        DATETIME,
    review_started_at   DATETIME,
    review_completed_at DATETIME,
    interview_scheduled_at DATETIME,
    interview_completed_at DATETIME,
    approved_at         DATETIME,
    rejection_reason    TEXT,
    refund_requested_at DATETIME,
    refund_processed_at DATETIME,
    refund_amount       DECIMAL(8,2),
    reviewer_id         INT UNSIGNED,
    interviewer_id      INT UNSIGNED,
    notes               TEXT,
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)       REFERENCES users(id)          ON DELETE CASCADE,
    FOREIGN KEY (track_id)      REFERENCES career_tracks(id)  ON DELETE RESTRICT,
    FOREIGN KEY (reviewer_id)   REFERENCES users(id)          ON DELETE SET NULL,
    FOREIGN KEY (interviewer_id)REFERENCES users(id)          ON DELETE SET NULL,
    INDEX idx_user_app   (user_id),
    INDEX idx_status     (status)
);

INSERT INTO verification_applications (user_id, track_id, status, payment_amount, payment_date, review_started_at) VALUES
(1, 4, 'under_review', 199.00, '2025-11-28 10:30:00', '2025-12-02 09:00:00'),
(2, 5, 'approved',      149.00, '2025-10-15 11:00:00', '2025-10-16 09:00:00'),
(3, 7, 'approved',      199.00, '2025-10-01 14:00:00', '2025-10-02 09:00:00'),
(4, 8, 'approved',      149.00, '2025-11-01 10:00:00', '2025-11-02 09:00:00'),
(5, 6, 'approved',      249.00, '2025-09-10 12:00:00', '2025-09-11 09:00:00'),
(6, 2, 'interview_scheduled', 99.00, '2025-12-01 16:00:00', '2025-12-02 09:00:00');

-- ============================================================
-- 5. VERIFICATION SCORES
-- ============================================================
CREATE TABLE verification_scores (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    application_id      INT UNSIGNED NOT NULL UNIQUE,
    user_id             INT UNSIGNED NOT NULL,
    projects_score      DECIMAL(5,2) DEFAULT 0 COMMENT 'Max 35',
    technical_score     DECIMAL(5,2) DEFAULT 0 COMMENT 'Max 30',
    communication_score DECIMAL(5,2) DEFAULT 0 COMMENT 'Max 15',
    github_score        DECIMAL(5,2) DEFAULT 0 COMMENT 'Max 10',
    consistency_score   DECIMAL(5,2) DEFAULT 0 COMMENT 'Max 10',
    total_score         DECIMAL(5,2) GENERATED ALWAYS AS (
                          projects_score + technical_score +
                          communication_score + github_score + consistency_score
                        ) STORED,
    rank_level          ENUM('bronze','silver','gold','platinum') GENERATED ALWAYS AS (
                          CASE
                            WHEN (projects_score+technical_score+communication_score+github_score+consistency_score) >= 90 THEN 'platinum'
                            WHEN (projects_score+technical_score+communication_score+github_score+consistency_score) >= 80 THEN 'gold'
                            WHEN (projects_score+technical_score+communication_score+github_score+consistency_score) >= 70 THEN 'silver'
                            ELSE 'bronze'
                          END
                        ) STORED,
    interview_notes     TEXT,
    is_public           TINYINT(1) DEFAULT 0,
    scored_by           INT UNSIGNED,
    scored_at           DATETIME,
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES verification_applications(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id)        REFERENCES users(id)                     ON DELETE CASCADE,
    FOREIGN KEY (scored_by)      REFERENCES users(id)                     ON DELETE SET NULL,
    INDEX idx_total (total_score),
    INDEX idx_rank  (rank_level)
);

INSERT INTO verification_scores (application_id, user_id, projects_score, technical_score, communication_score, github_score, consistency_score, is_public, scored_at) VALUES
(2, 2, 33.00, 27.00, 13.00, 9.00,  8.00,  1, '2025-10-20 16:00:00'),
(3, 3, 28.00, 23.00, 11.00, 8.00,  8.00,  1, '2025-10-08 16:00:00'),
(4, 4, 35.00, 28.00, 14.00, 9.00,  9.00,  1, '2025-11-08 16:00:00'),
(5, 5, 30.00, 26.00, 13.00, 8.00,  6.00,  1, '2025-09-18 16:00:00');

-- ============================================================
-- 6. STUDENT SKILLS
-- ============================================================
CREATE TABLE student_skills (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id     INT UNSIGNED NOT NULL,
    skill_name  VARCHAR(100) NOT NULL,
    skill_level ENUM('beginner','intermediate','advanced','expert') DEFAULT 'intermediate',
    years_exp   DECIMAL(3,1) DEFAULT 0,
    is_primary  TINYINT(1)   DEFAULT 0,
    created_at  DATETIME     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_skill (user_id),
    INDEX idx_skill_name (skill_name)
);

INSERT INTO student_skills (user_id, skill_name, skill_level, years_exp, is_primary) VALUES
(1,'React.js','advanced',1.5,1),(1,'JavaScript','expert',2.5,1),(1,'Node.js','intermediate',1.0,0),
(1,'MySQL','beginner',0.5,0),(1,'Python','intermediate',1.0,0),(1,'Tailwind CSS','advanced',1.5,0),
(2,'Python','expert',2.0,1),(2,'Django','advanced',1.5,1),(2,'PostgreSQL','intermediate',1.0,0),
(2,'REST APIs','advanced',1.5,0),(3,'Python','expert',2.5,1),(3,'SQL','advanced',2.0,1),
(3,'Tableau','intermediate',1.0,0),(3,'Power BI','intermediate',1.0,0),
(4,'Figma','expert',3.0,1),(4,'User Research','advanced',2.0,1),(4,'Adobe XD','intermediate',1.5,0),
(5,'Network Security','advanced',2.0,1),(5,'Kali Linux','advanced',1.5,1),(5,'Python','intermediate',1.0,0),
(6,'React','intermediate',0.8,1),(6,'TypeScript','intermediate',0.5,1),(6,'Tailwind CSS','advanced',1.0,0);

-- ============================================================
-- 7. STUDENT PROJECTS
-- ============================================================
CREATE TABLE student_projects (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id         INT UNSIGNED NOT NULL,
    project_name    VARCHAR(200) NOT NULL,
    description     TEXT,
    github_url      VARCHAR(500),
    live_demo_url   VARCHAR(500),
    screenshots     JSON,
    tech_stack      JSON,
    is_featured     TINYINT(1) DEFAULT 0,
    verification_status ENUM('pending','verified','rejected','fraud_detected') DEFAULT 'pending',
    verification_notes  TEXT,
    views           INT UNSIGNED DEFAULT 0,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_proj (user_id)
);

INSERT INTO student_projects (user_id, project_name, description, github_url, live_demo_url, tech_stack, is_featured, verification_status) VALUES
(1,'E-Commerce Platform','Full React + Node.js shopping platform with Stripe payments, admin panel, and order tracking','https://github.com/aryan/ecommerce','https://ecom-demo.aryandev.in','["React","Node.js","MySQL","Stripe","Redis"]',1,'verified'),
(1,'Student Analytics Dashboard','React + D3.js data visualization for tracking student performance metrics','https://github.com/aryan/dashboard',NULL,'["React","D3.js","Node.js","REST API"]',0,'verified'),
(1,'AI Resume Builder','Python Flask app using OpenAI API to generate ATS-optimized resumes','https://github.com/aryan/resume-ai',NULL,'["Python","Flask","OpenAI API","HTML"]',0,'pending'),
(2,'Django REST Blog API','Full-featured blog API with JWT auth, categories, tags, and image upload','https://github.com/priya/django-blog',NULL,'["Python","Django REST","PostgreSQL","JWT"]',1,'verified'),
(3,'Sales Analytics Dashboard','Interactive Tableau + Python dashboard for sales KPI tracking','https://github.com/rahul/sales-dash','https://sales-dash.vercel.app','["Python","Pandas","Tableau","SQL"]',1,'verified'),
(4,'Design System Library','80+ Figma component library with dark/light modes and accessibility audit','https://figma.com/sneha/design-system',NULL,'["Figma","Design Tokens","Accessibility"]',1,'verified'),
(5,'Network Vulnerability Scanner','Python tool for automated network scanning and CVE detection','https://github.com/karan/vuln-scan',NULL,'["Python","Nmap","Scapy","SQLite"]',1,'verified');

-- ============================================================
-- 8. STUDENT CERTIFICATES
-- ============================================================
CREATE TABLE student_certificates (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id             INT UNSIGNED NOT NULL,
    cert_name           VARCHAR(200) NOT NULL,
    issuer              VARCHAR(200),
    issue_date          DATE,
    expiry_date         DATE,
    credential_id       VARCHAR(200),
    credential_url      VARCHAR(500),
    file_url            VARCHAR(500),
    verification_status ENUM('pending','verified','invalid') DEFAULT 'pending',
    verified_at         DATETIME,
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_cert (user_id)
);

INSERT INTO student_certificates (user_id, cert_name, issuer, issue_date, credential_id, verification_status) VALUES
(1,'Meta Front-End Developer Certificate','Meta / Coursera','2025-01-15','7X9KN4M2','verified'),
(1,'AWS Cloud Practitioner','Amazon Web Services','2025-03-20','AWS-CLF-8842K','verified'),
(2,'Python for Everybody Specialization','University of Michigan / Coursera','2024-11-10','PY4E-2024-112','verified'),
(2,'Django REST Framework – Advanced','Udemy','2025-02-28','UC-44738292','verified'),
(3,'Google Data Analytics Certificate','Google / Coursera','2024-09-05','GDAT-2024-9421','verified'),
(4,'Google UX Design Certificate','Google / Coursera','2024-11-20','GUXD-2024-8813','verified'),
(5,'CompTIA Security+','CompTIA','2025-04-10','COMP001023891872','verified'),
(5,'CEH – Certified Ethical Hacker','EC-Council','2025-06-15','ECC5621082345','verified');

-- ============================================================
-- 9. COMPANY PROFILES (Recruiters)
-- ============================================================
CREATE TABLE companies (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id         INT UNSIGNED NOT NULL UNIQUE,
    company_name    VARCHAR(200) NOT NULL,
    website         VARCHAR(500),
    industry        VARCHAR(100),
    company_size    VARCHAR(50),
    logo_url        VARCHAR(500),
    description     TEXT,
    is_verified     TINYINT(1) DEFAULT 0,
    verified_at     DATETIME,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

INSERT INTO companies (user_id, company_name, website, industry, company_size, is_verified, verified_at) VALUES
(7,'TechFlow Pvt. Ltd.','https://techflow.in','Technology','11–50',1,'2025-09-01 10:00:00');

-- ============================================================
-- 10. RECRUITER PLANS & SUBSCRIPTIONS
-- ============================================================
CREATE TABLE recruiter_plans (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    plan_key        VARCHAR(30) NOT NULL UNIQUE,
    plan_name       VARCHAR(60) NOT NULL,
    price           DECIMAL(10,2) NOT NULL,
    candidate_limit INT,
    duration_days   INT NOT NULL DEFAULT 30,
    features        JSON,
    is_active       TINYINT(1) DEFAULT 1
);

INSERT INTO recruiter_plans (plan_key, plan_name, price, candidate_limit, duration_days) VALUES
('starter',    'Starter',    2000.00,  20,   30),
('growth',     'Growth',     5000.00,  75,   60),
('enterprise', 'Enterprise', 10000.00, NULL, 90);

CREATE TABLE recruiter_subscriptions (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_id      INT UNSIGNED NOT NULL,
    plan_id         INT UNSIGNED NOT NULL,
    payment_id      VARCHAR(200),
    payment_amount  DECIMAL(10,2),
    status          ENUM('active','expired','cancelled') DEFAULT 'active',
    starts_at       DATETIME,
    expires_at      DATETIME,
    candidates_viewed INT UNSIGNED DEFAULT 0,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (company_id) REFERENCES companies(id)        ON DELETE CASCADE,
    FOREIGN KEY (plan_id)    REFERENCES recruiter_plans(id)  ON DELETE RESTRICT,
    INDEX idx_company_sub (company_id)
);

INSERT INTO recruiter_subscriptions (company_id, plan_id, payment_amount, status, starts_at, expires_at) VALUES
(1, 2, 5000.00, 'active', '2025-11-01 00:00:00', '2025-12-31 23:59:59');

-- ============================================================
-- 11. RECRUITER — CANDIDATE INTERACTIONS
-- ============================================================
CREATE TABLE recruiter_candidate_views (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_id      INT UNSIGNED NOT NULL,
    candidate_id    INT UNSIGNED NOT NULL,
    viewed_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
    shortlisted     TINYINT(1) DEFAULT 0,
    shortlisted_at  DATETIME,
    notes           TEXT,
    INDEX idx_company_views (company_id),
    FOREIGN KEY (company_id)   REFERENCES companies(id) ON DELETE CASCADE,
    FOREIGN KEY (candidate_id) REFERENCES users(id)     ON DELETE CASCADE
);

INSERT INTO recruiter_candidate_views (company_id, candidate_id, shortlisted, shortlisted_at) VALUES
(1, 1, 1, '2025-12-03 11:00:00'),
(1, 2, 0, NULL),
(1, 4, 1, '2025-12-03 11:30:00');

-- ============================================================
-- 12. MESSAGES
-- ============================================================
CREATE TABLE messages (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sender_id       INT UNSIGNED NOT NULL,
    receiver_id     INT UNSIGNED NOT NULL,
    subject         VARCHAR(300),
    body            TEXT NOT NULL,
    is_read         TINYINT(1) DEFAULT 0,
    read_at         DATETIME,
    parent_id       INT UNSIGNED,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id)   REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (parent_id)   REFERENCES messages(id) ON DELETE SET NULL,
    INDEX idx_receiver (receiver_id, is_read),
    INDEX idx_sender   (sender_id)
);

INSERT INTO messages (sender_id, receiver_id, subject, body, is_read) VALUES
(7, 1, 'Interested in your profile — Full Stack Developer Opening',
 'Hello Aryan, we reviewed your GrowLoop verified profile and are very impressed with your score. We have a React + Node.js developer opening at ₹7 LPA. Would you be available for a quick call this week?',
 0),
(8, 1, 'Interview Confirmation — Dec 12, 3:00 PM IST',
 'Your technical interview is confirmed for December 12, 2025 at 3:00 PM IST. A Google Meet link will be sent to your registered email 30 minutes before. Good luck!',
 1);

-- ============================================================
-- 13. SKILL ASSESSMENT QUESTIONS
-- ============================================================
CREATE TABLE assessment_questions (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    track_id        INT UNSIGNED NOT NULL,
    question        TEXT NOT NULL,
    option_a        VARCHAR(400),
    option_b        VARCHAR(400),
    option_c        VARCHAR(400),
    option_d        VARCHAR(400),
    correct_option  ENUM('a','b','c','d') NOT NULL,
    explanation     TEXT,
    difficulty      ENUM('easy','medium','hard') DEFAULT 'medium',
    is_active       TINYINT(1) DEFAULT 1,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (track_id) REFERENCES career_tracks(id) ON DELETE CASCADE,
    INDEX idx_track_q (track_id)
);

INSERT INTO assessment_questions (track_id, question, option_a, option_b, option_c, option_d, correct_option, difficulty) VALUES
(4,'What is the purpose of the useEffect hook in React?','To handle state changes','To perform side effects in functional components','To create new components','To manage routing','b','medium'),
(4,'What is event delegation in JavaScript?','Assigning events to child elements','Passing events to a parent element','Removing event listeners','Creating custom events','b','medium'),
(4,'Which HTTP status code means "Not Found"?','200','301','400','404','d','easy'),
(5,'What does PEP 8 define?','Python package manager','Python style guide','Python error handling','Python testing framework','b','easy'),
(5,'In Python, what is a generator?','A class that generates random numbers','A function that returns an iterator using yield','A built-in function for loops','A decorator pattern','b','medium'),
(7,'What is the difference between INNER JOIN and LEFT JOIN in SQL?','No difference','INNER JOIN returns only matching rows; LEFT JOIN returns all rows from left table','LEFT JOIN is faster','INNER JOIN allows NULLs','b','medium'),
(8,'What does "affordance" mean in UX design?','The cost of a feature','A design element that signals how to use it','The load time of a page','Color contrast ratio','b','medium');

-- ============================================================
-- 14. ASSESSMENT ATTEMPTS
-- ============================================================
CREATE TABLE assessment_attempts (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id         INT UNSIGNED NOT NULL,
    track_id        INT UNSIGNED NOT NULL,
    total_questions INT NOT NULL,
    correct_answers INT DEFAULT 0,
    score_pct       DECIMAL(5,2),
    time_taken_sec  INT,
    status          ENUM('in_progress','completed','timed_out') DEFAULT 'in_progress',
    started_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    completed_at    DATETIME,
    FOREIGN KEY (user_id)  REFERENCES users(id)          ON DELETE CASCADE,
    FOREIGN KEY (track_id) REFERENCES career_tracks(id)  ON DELETE CASCADE,
    INDEX idx_user_attempt (user_id)
);

-- ============================================================
-- 15. REFUND REQUESTS
-- ============================================================
CREATE TABLE refund_requests (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    application_id      INT UNSIGNED NOT NULL,
    user_id             INT UNSIGNED NOT NULL,
    reason              TEXT,
    refund_amount       DECIMAL(8,2),
    bank_account_detail VARCHAR(500),
    upi_id              VARCHAR(100),
    status              ENUM('pending','approved','processed','rejected') DEFAULT 'pending',
    processed_by        INT UNSIGNED,
    processed_at        DATETIME,
    transaction_ref     VARCHAR(200),
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES verification_applications(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id)        REFERENCES users(id)                     ON DELETE CASCADE,
    FOREIGN KEY (processed_by)   REFERENCES users(id)                     ON DELETE SET NULL
);

-- ============================================================
-- 16. PAYMENTS LOG
-- ============================================================
CREATE TABLE payments (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    payer_id        INT UNSIGNED NOT NULL,
    payment_for     ENUM('student_verification','recruiter_plan','refund_out') NOT NULL,
    reference_id    INT UNSIGNED COMMENT 'application_id or subscription_id',
    gateway         VARCHAR(50) DEFAULT 'Razorpay',
    gateway_order_id VARCHAR(200),
    gateway_payment_id VARCHAR(200) UNIQUE,
    amount          DECIMAL(10,2) NOT NULL,
    currency        CHAR(3) DEFAULT 'INR',
    status          ENUM('created','captured','failed','refunded') DEFAULT 'created',
    captured_at     DATETIME,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (payer_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_gateway_payment (gateway_payment_id),
    INDEX idx_payer           (payer_id)
);

INSERT INTO payments (payer_id, payment_for, reference_id, gateway_payment_id, amount, status, captured_at) VALUES
(1, 'student_verification', 1, 'RZPY2847391', 199.00, 'captured', '2025-11-28 10:31:00'),
(2, 'student_verification', 2, 'RZPY2841002', 149.00, 'captured', '2025-10-15 11:01:00'),
(3, 'student_verification', 3, 'RZPY2839944', 199.00, 'captured', '2025-10-01 14:01:00'),
(4, 'student_verification', 4, 'RZPY2845512', 149.00, 'captured', '2025-11-01 10:01:00'),
(5, 'student_verification', 5, 'RZPY2833299', 249.00, 'captured', '2025-09-10 12:01:00'),
(6, 'student_verification', 6, 'RZPY2849100', 99.00,  'captured', '2025-12-01 16:01:00'),
(7, 'recruiter_plan',       1, 'RZPY2840021', 5000.00,'captured', '2025-11-01 00:01:00');

-- ============================================================
-- 17. NOTIFICATIONS
-- ============================================================
CREATE TABLE notifications (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id         INT UNSIGNED NOT NULL,
    type            ENUM('verification_update','new_message','interview_scheduled','score_released','refund_update','system') NOT NULL,
    title           VARCHAR(200) NOT NULL,
    body            TEXT,
    link            VARCHAR(500),
    is_read         TINYINT(1) DEFAULT 0,
    read_at         DATETIME,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_notif (user_id, is_read)
);

INSERT INTO notifications (user_id, type, title, body, is_read) VALUES
(1,'verification_update','Manual Review Started','Our team has started reviewing your projects and GitHub profile. Expected completion: Dec 10.',0),
(1,'new_message','New message from TechFlow Pvt. Ltd.','They are interested in your Full Stack Developer profile.',0),
(1,'interview_scheduled','Technical Interview Confirmed — Dec 12','Your interview is scheduled for December 12 at 3:00 PM IST.',1),
(2,'score_released','Your Verified Score is Live!','Congratulations! You scored 90/100 — Platinum Rank. Your profile is now visible to recruiters.',1),
(4,'score_released','Your Verified Score is Live!','Congratulations! You scored 95/100 — Platinum Rank. Your profile is now visible to recruiters.',1);

-- ============================================================
-- 18. FRAUD DETECTION LOG
-- ============================================================
CREATE TABLE fraud_reports (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    application_id  INT UNSIGNED NOT NULL,
    user_id         INT UNSIGNED NOT NULL,
    fraud_type      ENUM('ai_generated_code','copied_repo','fake_certificate','false_experience','other') NOT NULL,
    description     TEXT,
    evidence_url    VARCHAR(500),
    reviewed_by     INT UNSIGNED,
    action_taken    ENUM('warning','profile_suspended','permanently_rejected','no_action') DEFAULT 'no_action',
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES verification_applications(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id)        REFERENCES users(id)                     ON DELETE CASCADE,
    FOREIGN KEY (reviewed_by)    REFERENCES users(id)                     ON DELETE SET NULL
);

-- ============================================================
-- 19. PLATFORM REVENUE LOG
-- ============================================================
CREATE TABLE revenue_log (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    payment_id      INT UNSIGNED NOT NULL,
    source          ENUM('student_fee','recruiter_plan','featured_profile','premium_verification','mock_interview') NOT NULL,
    gross_amount    DECIMAL(10,2) NOT NULL,
    refund_reserve  DECIMAL(10,2) DEFAULT 0,
    net_revenue     DECIMAL(10,2) NOT NULL,
    recorded_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (payment_id) REFERENCES payments(id) ON DELETE CASCADE
);

INSERT INTO revenue_log (payment_id, source, gross_amount, refund_reserve, net_revenue) VALUES
(1,'student_fee',199.00,149.00,50.00),
(2,'student_fee',149.00,112.00,37.00),
(3,'student_fee',199.00,149.00,50.00),
(4,'student_fee',149.00,112.00,37.00),
(5,'student_fee',249.00,187.00,62.00),
(6,'student_fee', 99.00, 70.00,29.00),
(7,'recruiter_plan',5000.00,0,5000.00);

-- ============================================================
-- 20. ADMIN AUDIT LOG
-- ============================================================
CREATE TABLE admin_audit_log (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    admin_id    INT UNSIGNED NOT NULL,
    action      VARCHAR(200) NOT NULL,
    entity_type VARCHAR(60),
    entity_id   INT UNSIGNED,
    details     JSON,
    ip_address  VARCHAR(45),
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_admin_log (admin_id)
);

-- ============================================================
-- 21. USEFUL VIEWS
-- ============================================================

-- View: All verified public profiles with scores
CREATE OR REPLACE VIEW view_verified_talent AS
SELECT
    u.id                    AS user_id,
    u.full_name,
    u.city,
    u.availability,
    ct.track_name,
    ct.track_key,
    vs.total_score,
    vs.rank_level,
    vs.projects_score,
    vs.technical_score,
    vs.communication_score,
    vs.github_score,
    vs.consistency_score,
    vs.interview_notes,
    u.github_url,
    u.portfolio_url,
    va.approved_at
FROM users u
JOIN verification_applications va ON va.user_id = u.id AND va.status = 'approved'
JOIN career_tracks ct              ON ct.id = va.track_id
JOIN verification_scores vs        ON vs.application_id = va.id AND vs.is_public = 1
WHERE u.is_active = 1
ORDER BY vs.total_score DESC;

-- View: Revenue summary
CREATE OR REPLACE VIEW view_revenue_summary AS
SELECT
    source,
    COUNT(*)              AS transactions,
    SUM(gross_amount)     AS total_gross,
    SUM(refund_reserve)   AS total_refund_reserve,
    SUM(net_revenue)      AS total_net_revenue
FROM revenue_log
GROUP BY source;

-- View: Application pipeline (admin)
CREATE OR REPLACE VIEW view_application_pipeline AS
SELECT
    status,
    COUNT(*) AS count
FROM verification_applications
GROUP BY status;

-- ============================================================
-- 22. STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- Approve an application and release the profile
CREATE PROCEDURE approve_application(
    IN p_application_id INT UNSIGNED,
    IN p_projects       DECIMAL(5,2),
    IN p_technical      DECIMAL(5,2),
    IN p_communication  DECIMAL(5,2),
    IN p_github         DECIMAL(5,2),
    IN p_consistency    DECIMAL(5,2),
    IN p_notes          TEXT,
    IN p_scored_by      INT UNSIGNED
)
BEGIN
    DECLARE v_user_id INT UNSIGNED;

    SELECT user_id INTO v_user_id
    FROM verification_applications
    WHERE id = p_application_id;

    -- Insert score
    INSERT INTO verification_scores
        (application_id, user_id, projects_score, technical_score, communication_score, github_score, consistency_score, interview_notes, is_public, scored_by, scored_at)
    VALUES
        (p_application_id, v_user_id, p_projects, p_technical, p_communication, p_github, p_consistency, p_notes, 1, p_scored_by, NOW())
    ON DUPLICATE KEY UPDATE
        projects_score      = p_projects,
        technical_score     = p_technical,
        communication_score = p_communication,
        github_score        = p_github,
        consistency_score   = p_consistency,
        interview_notes     = p_notes,
        is_public           = 1,
        scored_by           = p_scored_by,
        scored_at           = NOW();

    -- Update application status
    UPDATE verification_applications
    SET status = 'approved', approved_at = NOW()
    WHERE id = p_application_id;

    -- Send notification
    INSERT INTO notifications (user_id, type, title, body)
    VALUES (v_user_id, 'score_released',
            'Your Verified Score is Live!',
            'Congratulations! Your profile is now visible to recruiters. Check your scorecard.');
END $$

-- Process a refund request
CREATE PROCEDURE process_refund(
    IN p_application_id INT UNSIGNED,
    IN p_admin_id       INT UNSIGNED
)
BEGIN
    DECLARE v_user_id       INT UNSIGNED;
    DECLARE v_refund_amount DECIMAL(8,2);

    SELECT va.user_id, ct.refund_amount
    INTO v_user_id, v_refund_amount
    FROM verification_applications va
    JOIN career_tracks ct ON ct.id = va.track_id
    WHERE va.id = p_application_id;

    INSERT INTO refund_requests (application_id, user_id, refund_amount, status, processed_by, processed_at)
    VALUES (p_application_id, v_user_id, v_refund_amount, 'processed', p_admin_id, NOW());

    UPDATE verification_applications
    SET status = 'refund_processed', refund_processed_at = NOW(), refund_amount = v_refund_amount
    WHERE id = p_application_id;

    INSERT INTO notifications (user_id, type, title, body)
    VALUES (v_user_id, 'refund_update',
            CONCAT('Refund of ₹', v_refund_amount, ' Processed'),
            'Your refund has been processed. Your verified profile remains active and visible to recruiters.');
END $$

DELIMITER ;

-- ============================================================
-- END OF GROWLOOP VERIFIED DATABASE
-- ============================================================
-- To run: mysql -u root -p123 < growloop.sql
-- Or paste in phpMyAdmin Query tab after selecting the DB
-- ============================================================
