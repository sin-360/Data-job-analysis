-- Comprehensive job application tracking schema
BEGIN;

-- Core tables
CREATE TABLE IF NOT EXISTS companies (
    company_id SERIAL PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    industry VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS job_postings (
    job_id SERIAL PRIMARY KEY,
    company_id INT REFERENCES companies(company_id),
    title VARCHAR(255) NOT NULL,
    salary_min DECIMAL(10,2),
    salary_max DECIMAL(10,2),
    location VARCHAR(255),
    remote_policy VARCHAR(50),
    posted_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS skills (
    skill_id SERIAL PRIMARY KEY,
    skill_name VARCHAR(100) UNIQUE NOT NULL,
    category VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS job_skills (
    job_id INT REFERENCES job_postings(job_id),
    skill_id INT REFERENCES skills(skill_id),
    is_required BOOLEAN DEFAULT true,
    PRIMARY KEY (job_id, skill_id)
);

CREATE TABLE IF NOT EXISTS applications (
    application_id SERIAL PRIMARY KEY,
    job_id INT REFERENCES job_postings(job_id),
    applied_date DATE NOT NULL,
    status VARCHAR(50) NOT NULL,
    resume_version VARCHAR(255),
    cover_letter_version VARCHAR(255),
    contact_name TEXT,
    next_followup_date DATE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Useful views
CREATE OR REPLACE VIEW v_application_status AS
SELECT 
    a.application_id,
    j.title,
    c.company_name,
    a.applied_date,
    a.status,
    a.next_followup_date,
    CASE 
        WHEN a.next_followup_date < CURRENT_DATE THEN 'Overdue'
        WHEN a.next_followup_date = CURRENT_DATE THEN 'Due Today'
        ELSE 'Upcoming'
    END as followup_status
FROM applications a
JOIN job_postings j ON a.job_id = j.job_id
JOIN companies c ON j.company_id = c.company_id;

CREATE OR REPLACE VIEW v_required_skills_analysis AS
SELECT 
    s.skill_name,
    s.category,
    COUNT(*) as times_required,
    AVG(j.salary_max) as avg_max_salary
FROM job_skills js
JOIN skills s ON js.skill_id = s.skill_id
JOIN job_postings j ON js.job_id = j.job_id
WHERE js.is_required = true
GROUP BY s.skill_name, s.category
ORDER BY times_required DESC;

-- Indices for performance
CREATE INDEX IF NOT EXISTS idx_applications_status ON applications(status);
CREATE INDEX IF NOT EXISTS idx_job_postings_company ON job_postings(company_id);
CREATE INDEX IF NOT EXISTS idx_job_skills_skill ON job_skills(skill_id);

COMMIT;