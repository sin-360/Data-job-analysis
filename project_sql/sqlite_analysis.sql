-- Basic analysis queries for SQLite
-- 1. Top Paying Jobs
SELECT 
    j.job_title,
    j.job_location,
    j.salary_year_avg,
    c.name as company_name
FROM job_postings_fact j
JOIN company_dim c ON j.company_id = c.company_id
WHERE j.salary_year_avg IS NOT NULL
ORDER BY j.salary_year_avg DESC
LIMIT 10;

-- 2. Most In-Demand Skills
SELECT 
    s.skills,
    s.type,
    COUNT(*) as job_count,
    ROUND(AVG(j.salary_year_avg), 2) as avg_salary
FROM skills_dim s
JOIN skills_job_dim sj ON s.skill_id = sj.skill_id
JOIN job_postings_fact j ON sj.job_id = j.job_id
GROUP BY s.skills, s.type
ORDER BY job_count DESC;

-- 3. Remote Work Analysis
SELECT 
    job_title_short,
    COUNT(*) as job_count,
    ROUND(AVG(salary_year_avg), 2) as avg_salary,
    SUM(job_work_from_home) as remote_jobs
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY job_count DESC;

-- 4. Company Analysis
SELECT 
    c.name as company_name,
    COUNT(*) as job_count,
    ROUND(AVG(j.salary_year_avg), 2) as avg_salary,
    GROUP_CONCAT(DISTINCT s.skills) as required_skills
FROM company_dim c
JOIN job_postings_fact j ON c.company_id = j.company_id
LEFT JOIN skills_job_dim sj ON j.job_id = sj.job_id
LEFT JOIN skills_dim s ON sj.skill_id = s.skill_id
GROUP BY c.name
ORDER BY job_count DESC;