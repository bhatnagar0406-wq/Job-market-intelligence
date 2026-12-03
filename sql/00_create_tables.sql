CREATE DATABASE IF NOT EXISTS job_market;
USE job_market;

DROP TABLE IF EXISTS job_skills;
DROP TABLE IF EXISTS jobs;

CREATE TABLE jobs (
  job_id INT PRIMARY KEY,
  role VARCHAR(60),
  level VARCHAR(20),
  job_title VARCHAR(255),
  company_name VARCHAR(255),
  city VARCHAR(100),
  job_schedule_type VARCHAR(60),
  is_internship TINYINT,
  work_from_home TINYINT,
  posted_date DATE,
  month TINYINT,
  n_skills INT,
  has_skills TINYINT,
  job_via VARCHAR(255),
  is_core_role TINYINT,
  location_precision VARCHAR(20)
);

CREATE TABLE job_skills (
  job_id INT,
  skill VARCHAR(60),
  skill_category VARCHAR(40),
  FOREIGN KEY (job_id) REFERENCES jobs(job_id)
);
