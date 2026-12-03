-- Analysis queries (MySQL 8.0). Run after loading the tables.
USE job_market;

-- 0. Load check (expect 7333, 24845, 5145)
SELECT (SELECT COUNT(*) FROM jobs) AS jobs_rows,
       (SELECT COUNT(*) FROM job_skills) AS skill_rows,
       (SELECT COUNT(*) FROM jobs WHERE is_core_role = 1) AS core_rows;

-- 1. Denominators: postings and postings that list skills, by core role
SELECT role, COUNT(*) AS postings, SUM(has_skills) AS postings_with_skills
FROM jobs
WHERE is_core_role = 1
GROUP BY role WITH ROLLUP;

-- 2. Top 15 skills in core roles (share of postings that list skills)
SELECT s.skill,
       COUNT(DISTINCT s.job_id) AS postings,
       ROUND(100 * COUNT(DISTINCT s.job_id) /
         (SELECT COUNT(*) FROM jobs WHERE is_core_role = 1 AND has_skills = 1), 1) AS pct_of_postings_with_skills
FROM job_skills s
JOIN jobs j ON j.job_id = s.job_id
WHERE j.is_core_role = 1
GROUP BY s.skill
ORDER BY postings DESC
LIMIT 15;

-- 3. Top 10 skills per core role (CTE + window function)
WITH counts AS (
  SELECT j.role, s.skill, COUNT(DISTINCT j.job_id) AS postings
  FROM jobs j
  JOIN job_skills s ON s.job_id = j.job_id
  WHERE j.is_core_role = 1
  GROUP BY j.role, s.skill
),
ranked AS (
  SELECT role, skill, postings,
         RANK() OVER (PARTITION BY role ORDER BY postings DESC) AS rnk
  FROM counts
)
SELECT role, rnk, skill, postings
FROM ranked
WHERE rnk <= 10
ORDER BY role, rnk;

-- 4. Skills in entry-level and intern postings (denominator: 339)
SELECT s.skill,
       COUNT(DISTINCT j.job_id) AS postings,
       ROUND(100 * COUNT(DISTINCT j.job_id) /
         (SELECT COUNT(*) FROM jobs
          WHERE is_core_role = 1 AND has_skills = 1 AND level IN ('Entry', 'Intern/Trainee')), 1) AS pct_of_entry_postings
FROM jobs j
JOIN job_skills s ON s.job_id = j.job_id
WHERE j.is_core_role = 1 AND j.level IN ('Entry', 'Intern/Trainee')
GROUP BY s.skill
ORDER BY postings DESC
LIMIT 15;

-- 5. SQL / Excel / Power BI combinations in core roles
WITH f AS (
  SELECT j.job_id,
         MAX(s.skill = 'sql')      AS sql_f,
         MAX(s.skill = 'excel')    AS excel_f,
         MAX(s.skill = 'power bi') AS pbi_f
  FROM jobs j
  JOIN job_skills s ON s.job_id = j.job_id
  WHERE j.is_core_role = 1
  GROUP BY j.job_id
)
SELECT sql_f, excel_f, pbi_f, COUNT(*) AS postings
FROM f
GROUP BY sql_f, excel_f, pbi_f
ORDER BY postings DESC;

-- 6. Top cities (only postings that name a city)
SELECT city, COUNT(*) AS postings
FROM jobs
WHERE is_core_role = 1 AND location_precision = 'City'
GROUP BY city
ORDER BY postings DESC
LIMIT 10;

-- 7. Employer concentration in Hyderabad
WITH c AS (
  SELECT company_name, COUNT(*) AS postings
  FROM jobs
  WHERE is_core_role = 1 AND city = 'Hyderabad'
  GROUP BY company_name
)
SELECT company_name,
       postings,
       ROUND(100 * postings / SUM(postings) OVER (), 1) AS pct_of_hyderabad
FROM c
ORDER BY postings DESC
LIMIT 10;

-- 8. Remote-flagged share by role
SELECT role, COUNT(*) AS postings,
       ROUND(100 * AVG(work_from_home), 1) AS pct_remote
FROM jobs
WHERE is_core_role = 1
GROUP BY role;

-- 9. Posting volume by month
SELECT month, COUNT(*) AS postings
FROM jobs
WHERE is_core_role = 1
GROUP BY month
ORDER BY month;
