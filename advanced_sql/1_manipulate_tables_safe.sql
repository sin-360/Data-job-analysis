-- advanced_sql/1_manipulate_tables_safe.sql
-- Non-destructive, transactional version of the original manipulate tables example.
-- Postgres-flavored (uses ON CONFLICT for upserts). If you use another engine (SQLite, MySQL),
-- see README_enhancements.md for adaptation notes.

BEGIN;

-- Create the table only if it doesn't already exist. Use a primary key to allow safe upserts.
CREATE TABLE IF NOT EXISTS job_applied (
  job_id INT PRIMARY KEY,
  application_sent_date DATE,
  custom_resume BOOLEAN,
  resume_file_name VARCHAR(255),
  cover_letter_sent BOOLEAN,
  cover_letter_file_name VARCHAR(255),
  status VARCHAR(50),
  contact_name TEXT
);

-- Insert sample rows. If a row with the same job_id already exists, update it (upsert).
INSERT INTO job_applied (
  job_id, application_sent_date, custom_resume, resume_file_name,
  cover_letter_sent, cover_letter_file_name, status, contact_name
) VALUES
  (1, '2024-02-01', true,  'resume_01.pdf', true,  'cover_letter_01.pdf', 'submitted',            'Erlich Bachman'),
  (2, '2024-02-02', false, 'resume_02.pdf', false, NULL,                  'interview scheduled',  'Dinesh Chugtai'),
  (3, '2024-02-03', true,  'resume_03.pdf', true,  'cover_letter_03.pdf', 'ghosted',              'Bertram Gilfoyle'),
  (4, '2024-02-04', true,  'resume_04.pdf', false, NULL,                  'submitted',            'Jian Yang'),
  (5, '2024-02-05', false, 'resume_05.pdf', true,  'cover_letter_05.pdf', 'rejected',             'Big Head')
ON CONFLICT (job_id) DO UPDATE SET
  application_sent_date = EXCLUDED.application_sent_date,
  custom_resume          = EXCLUDED.custom_resume,
  resume_file_name       = EXCLUDED.resume_file_name,
  cover_letter_sent      = EXCLUDED.cover_letter_sent,
  cover_letter_file_name = EXCLUDED.cover_letter_file_name,
  status                 = EXCLUDED.status,
  contact_name           = EXCLUDED.contact_name;

COMMIT;

-- Quick validation queries (run after the script completes):
-- 1) Show all rows
SELECT * FROM job_applied ORDER BY job_id;

-- 2) Count by status
SELECT status, COUNT(*) AS cnt
FROM job_applied
GROUP BY status
ORDER BY cnt DESC;

-- 3) Applications with cover letters
SELECT job_id, resume_file_name, cover_letter_file_name, contact_name
FROM job_applied
WHERE cover_letter_sent = TRUE;

-- 4) Applied with custom resume
SELECT job_id, application_sent_date, custom_resume
FROM job_applied
WHERE custom_resume = TRUE;

-- Notes:
-- - This file is safe to run multiple times: it will create the table only if missing and upsert the sample rows.
-- - It does NOT DROP the table or remove data.
-- - If you use SQLite or MySQL, adapt the BOOLEAN type and upsert syntax (SQLite uses "INSERT OR REPLACE" or
--   "ON CONFLICT" depending on version; MySQL uses "ON DUPLICATE KEY UPDATE"). See README_enhancements.md.
