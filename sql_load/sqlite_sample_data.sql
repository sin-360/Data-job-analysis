-- Sample data for SQLite
-- Companies
INSERT INTO company_dim (company_id, name, link) VALUES
(1, 'TechCorp', 'https://techcorp.com'),
(2, 'DataCo', 'https://dataco.com'),
(3, 'AI Systems', 'https://aisystems.com');

-- Skills
INSERT INTO skills_dim (skill_id, skills, type) VALUES
(1, 'Python', 'Programming'),
(2, 'SQL', 'Database'),
(3, 'Machine Learning', 'AI/ML'),
(4, 'Data Visualization', 'Analytics'),
(5, 'Statistics', 'Mathematics');

-- Job Postings
INSERT INTO job_postings_fact (
    job_id, company_id, job_title_short, job_title, 
    job_location, job_schedule_type, job_work_from_home, 
    salary_year_avg
) VALUES
(1, 1, 'Data Analyst', 'Senior Data Analyst', 'New York, NY', 'Full-time', 0, 95000),
(2, 1, 'Data Scientist', 'Data Scientist II', 'San Francisco, CA', 'Full-time', 1, 135000),
(3, 2, 'Data Engineer', 'Senior Data Engineer', 'Remote', 'Full-time', 1, 145000);

-- Skills Requirements
INSERT INTO skills_job_dim (job_id, skill_id) VALUES
(1, 1), (1, 2), -- Data Analyst needs Python and SQL
(2, 1), (2, 2), (2, 3), -- Data Scientist needs Python, SQL, and ML
(3, 1), (3, 2); -- Data Engineer needs Python and SQL