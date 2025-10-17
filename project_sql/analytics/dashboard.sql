-- Sample data and analytics queries

-- Insert sample companies
INSERT INTO companies (company_name, industry) VALUES
('TechCorp', 'Technology'),
('DataCo', 'Data Analytics'),
('AI Systems', 'Artificial Intelligence'),
('CloudNet', 'Cloud Computing')
ON CONFLICT (company_id) DO NOTHING;

-- Insert sample job postings
INSERT INTO job_postings (company_id, title, salary_min, salary_max, location, remote_policy) 
SELECT 
    c.company_id,
    'Senior Data Engineer',
    120000,
    180000,
    'New York, NY',
    'Hybrid'
FROM companies c WHERE c.company_name = 'DataCo'
UNION ALL
SELECT 
    c.company_id,
    'ML Engineer',
    140000,
    200000,
    'San Francisco, CA',
    'Remote'
FROM companies c WHERE c.company_name = 'AI Systems';

-- Insert common skills
INSERT INTO skills (skill_name, category) VALUES
('Python', 'Programming'),
('SQL', 'Database'),
('Machine Learning', 'AI/ML'),
('AWS', 'Cloud'),
('Spark', 'Big Data'),
('Docker', 'DevOps')
ON CONFLICT (skill_name) DO NOTHING;

-- Link skills to jobs
INSERT INTO job_skills (job_id, skill_id, is_required)
SELECT j.job_id, s.skill_id, true
FROM job_postings j
CROSS JOIN skills s
WHERE j.title = 'Senior Data Engineer' 
AND s.skill_name IN ('Python', 'SQL', 'Spark');

-- Analytics Queries

-- 1. Application Success Rate by Company
SELECT 
    c.company_name,
    COUNT(a.application_id) as total_applications,
    SUM(CASE WHEN a.status = 'interview scheduled' THEN 1 ELSE 0 END) as interviews,
    ROUND(100.0 * SUM(CASE WHEN a.status = 'interview scheduled' THEN 1 ELSE 0 END) / COUNT(a.application_id), 2) as success_rate
FROM applications a
JOIN job_postings j ON a.job_id = j.job_id
JOIN companies c ON j.company_id = c.company_id
GROUP BY c.company_name
ORDER BY success_rate DESC;

-- 2. Most Valuable Skills (by salary)
SELECT 
    s.skill_name,
    COUNT(DISTINCT js.job_id) as job_count,
    ROUND(AVG(j.salary_max)) as avg_max_salary
FROM skills s
JOIN job_skills js ON s.skill_id = js.skill_id
JOIN job_postings j ON js.job_id = j.job_id
GROUP BY s.skill_name
HAVING COUNT(DISTINCT js.job_id) > 1
ORDER BY avg_max_salary DESC;

-- 3. Application Pipeline Status
SELECT 
    status,
    COUNT(*) as count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) as percentage
FROM applications
GROUP BY status
ORDER BY count DESC;

-- 4. Follow-up Calendar
SELECT 
    a.next_followup_date,
    c.company_name,
    j.title,
    a.status,
    a.notes
FROM applications a
JOIN job_postings j ON a.job_id = j.job_id
JOIN companies c ON j.company_id = c.company_id
WHERE a.next_followup_date >= CURRENT_DATE
ORDER BY a.next_followup_date;