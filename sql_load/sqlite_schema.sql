-- SQLite-compatible schema
CREATE TABLE IF NOT EXISTS company_dim (
    company_id INTEGER PRIMARY KEY,
    name TEXT,
    link TEXT,
    link_google TEXT,
    thumbnail TEXT
);

CREATE TABLE IF NOT EXISTS skills_dim (
    skill_id INTEGER PRIMARY KEY,
    skills TEXT,
    type TEXT
);

CREATE TABLE IF NOT EXISTS job_postings_fact (
    job_id INTEGER PRIMARY KEY,
    company_id INTEGER,
    job_title_short TEXT,
    job_title TEXT,
    job_location TEXT,
    job_via TEXT,
    job_schedule_type TEXT,
    job_work_from_home INTEGER, -- Boolean as INTEGER (0/1)
    search_location TEXT,
    job_posted_date TEXT, -- SQLite doesn't have TIMESTAMP
    job_no_degree_mention INTEGER, -- Boolean as INTEGER
    job_health_insurance INTEGER, -- Boolean as INTEGER
    job_country TEXT,
    salary_rate TEXT,
    salary_year_avg REAL,
    salary_hour_avg REAL,
    FOREIGN KEY (company_id) REFERENCES company_dim (company_id)
);

CREATE TABLE IF NOT EXISTS skills_job_dim (
    job_id INTEGER,
    skill_id INTEGER,
    PRIMARY KEY (job_id, skill_id),
    FOREIGN KEY (job_id) REFERENCES job_postings_fact (job_id),
    FOREIGN KEY (skill_id) REFERENCES skills_dim (skill_id)
);

-- Create indices for better performance
CREATE INDEX IF NOT EXISTS idx_company_name ON company_dim(name);
CREATE INDEX IF NOT EXISTS idx_job_salary ON job_postings_fact(salary_year_avg);
CREATE INDEX IF NOT EXISTS idx_job_title ON job_postings_fact(job_title_short);
CREATE INDEX IF NOT EXISTS idx_skills ON skills_dim(skills);