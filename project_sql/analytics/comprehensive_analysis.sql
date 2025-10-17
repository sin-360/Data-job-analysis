-- Comprehensive analytics dashboard queries
-- Run these queries to analyze job market trends

-- 1. Overall Market Overview
WITH stats AS (
    SELECT 
        COUNT(DISTINCT job_id) as total_jobs,
        COUNT(DISTINCT company_id) as total_companies,
        ROUND(AVG(salary_year_avg)) as avg_salary,
        COUNT(DISTINCT CASE WHEN job_work_from_home THEN job_id END) as remote_jobs
    FROM job_postings_fact
)
SELECT 
    total_jobs,
    total_companies,
    avg_salary,
    remote_jobs,
    ROUND(remote_jobs::float / total_jobs * 100, 2) as remote_percentage
FROM stats;

-- 2. Top In-Demand Skills
SELECT *
FROM mv_skills_demand
LIMIT 15;

-- 3. Salary Trends by Role
SELECT *
FROM mv_salary_trends
WHERE job_title_short IN ('Data Analyst', 'Data Scientist', 'Data Engineer')
AND month >= CURRENT_DATE - INTERVAL '6 months'
ORDER BY month DESC, job_title_short;

-- 4. Remote Work Analysis
SELECT 
    job_location,
    COUNT(*) as job_count,
    ROUND(AVG(salary_year_avg)) as avg_salary,
    COUNT(DISTINCT company_id) as company_count
FROM job_postings_fact
WHERE job_work_from_home = true
GROUP BY job_location
HAVING COUNT(*) > 10
ORDER BY job_count DESC;

-- 5. Company Hiring Patterns
SELECT 
    c.name as company_name,
    COUNT(j.job_id) as open_positions,
    ROUND(AVG(j.salary_year_avg)) as avg_salary,
    COUNT(DISTINCT CASE WHEN j.job_work_from_home THEN j.job_id END) as remote_jobs,
    STRING_AGG(DISTINCT s.skills, ', ' ORDER BY s.skills) as top_required_skills
FROM company_dim c
JOIN job_postings_fact j ON c.company_id = j.company_id
LEFT JOIN skills_job_dim sj ON j.job_id = sj.job_id
LEFT JOIN skills_dim s ON sj.skill_id = s.skill_id
GROUP BY c.company_id, c.name
HAVING COUNT(j.job_id) >= 5
ORDER BY open_positions DESC
LIMIT 20;

-- 6. Required Skills Correlation
WITH skill_pairs AS (
    SELECT 
        s1.skills as skill1,
        s2.skills as skill2,
        COUNT(DISTINCT j1.job_id) as jobs_together
    FROM skills_job_dim sj1
    JOIN skills_job_dim sj2 ON sj1.job_id = sj2.job_id AND sj1.skill_id < sj2.skill_id
    JOIN skills_dim s1 ON sj1.skill_id = s1.skill_id
    JOIN skills_dim s2 ON sj2.skill_id = s2.skill_id
    JOIN job_postings_fact j1 ON sj1.job_id = j1.job_id
    GROUP BY s1.skills, s2.skills
    HAVING COUNT(DISTINCT j1.job_id) >= 10
)
SELECT 
    skill1,
    skill2,
    jobs_together,
    ROUND(AVG(j.salary_year_avg)) as avg_salary_with_both
FROM skill_pairs sp
JOIN skills_dim s1 ON sp.skill1 = s1.skills
JOIN skills_dim s2 ON sp.skill2 = s2.skills
JOIN skills_job_dim sj1 ON s1.skill_id = sj1.skill_id
JOIN skills_job_dim sj2 ON s2.skill_id = sj2.skill_id
JOIN job_postings_fact j ON sj1.job_id = j.job_id
WHERE sj1.job_id = sj2.job_id
GROUP BY skill1, skill2, jobs_together
ORDER BY avg_salary_with_both DESC
LIMIT 20;

-- 7. Location-Based Salary Analysis
SELECT 
    job_location,
    job_title_short,
    COUNT(*) as position_count,
    ROUND(AVG(salary_year_avg)) as avg_salary,
    ROUND(MIN(salary_year_avg)) as min_salary,
    ROUND(MAX(salary_year_avg)) as max_salary,
    ROUND(STDDEV(salary_year_avg)) as salary_stddev
FROM job_postings_fact
WHERE 
    salary_year_avg IS NOT NULL 
    AND job_location != 'Anywhere'
GROUP BY job_location, job_title_short
HAVING COUNT(*) >= 5
ORDER BY avg_salary DESC;

-- 8. Data Quality Report
SELECT * FROM check_data_quality();