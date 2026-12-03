# India Data Analyst Job Market Analysis

**What skills do Data, Business and BI Analyst job postings in India actually ask for?**
An end-to-end analytics project: cleaning scraped postings in Python, building a MySQL database, answering questions with SQL, and grouping postings into skill profiles with K-means clustering.

## Data

- **Source:** [`lukebarousse/data_jobs`](https://huggingface.co/datasets/lukebarousse/data_jobs) on Hugging Face (scraped job postings, 2023; Apache-2.0 license).
- **Scope used:** postings where `job_country = India` (about 51,000 rows), narrowed to analyst roles.
- **Not included in this repo:** the raw file (about 231 MB). Download it from the link above.

| Group | Postings |
|---|---|
| Analyst-type postings after cleaning | 7,333 |
| Core roles (Data / Business / BI-Reporting Analyst) | 5,145 |
| Core postings that list at least one skill | 4,159 |

Skill percentages below use **postings that list skills** as the denominator (Data Analyst 3,097; Business Analyst 506; BI / Reporting 556).

## Method

1. **Filter and clean (Python, Pandas).** Kept India rows, removed duplicate postings (same title, company and city), parsed dates.
2. **Roles from job titles.** The dataset's own role label was sometimes wrong, so I assigned roles with keyword rules on the title (Data Analyst, Business Analyst, BI / Reporting Analyst, plus other analyst groups kept separate).
3. **Level from title keywords** (Intern/Trainee, Entry, Senior+, Not specified). This is an approximation; about 70% of titles state no level.
4. **Cities.** Standardized names (for example Bangalore to Bengaluru, Secunderabad merged into Hyderabad) and flagged how precise each location is (city, state only, country only, remote).
5. **Skills.** Skill lists were extracted by the dataset's author. I deduplicated them per posting, merged aliases, and dropped ambiguous tokens (`go`, `flow`, `apl`, `gdpr`).
6. **MySQL.** Loaded two tables, `jobs` and `job_skills`, and analyzed them with joins, CTEs and window functions (see `/sql`).
7. **Clustering (Python, scikit-learn).** K-means on a binary skill matrix (skills in at least 2% of postings, 4,114 postings), k = 4, 30 restarts.

## Key findings

**Skill demand across core roles (n = 4,159 postings with skills)**

| Skill | Share of postings |
|---|---|
| SQL | 67.8% |
| Excel | 44.8% |
| Python | 42.7% |
| Tableau | 37.6% |
| Power BI | 29.5% |

**By role**

| Skill | Data Analyst | Business Analyst | BI / Reporting |
|---|---|---|---|
| SQL | 68.8% | 60.5% | 68.5% |
| Python | 46.9% | 26.9% | 33.3% |
| Excel | 44.1% | 48.6% | 45.5% |
| Tableau | 37.4% | 30.0% | 45.5% |
| Power BI | 28.4% | 17.2% | 46.8% |

- SQL is the most common skill in all three roles.
- Python separates Data Analyst postings (47%) from Business Analyst postings (27%).
- Power BI is most common in BI / Reporting roles (47%).

**Entry-level and intern postings (n = 339 with skills):** SQL 65.8%, Excel 56.9%, Python 46.3%, Tableau 33.6%, Power BI 28.9%, R 21.5%.

**Tool combinations:** only 9.2% of postings list SQL, Excel and Power BI together; about 41% list SQL alongside Excel and/or Power BI.

**Remote flag:** Business Analyst 19.9%, Data Analyst 17.0%, BI / Reporting 13.5% of core postings.

**Cities (postings that name a city, about 41% of core postings):** Hyderabad 1,046, Bengaluru 262, Mumbai 98, Pune 75, Gurugram 73. No single employer accounts for more than 1.3% of Hyderabad's postings. Hyderabad is likely over-represented in this dataset because of how it was collected, so this should not be read as Hyderabad being India's leading analyst market.

**Monthly volume:** postings peak in November (685) and are lowest in May (231), with 61% from July to December. This probably reflects scraper coverage rather than real hiring seasonality.

## Skill profiles (K-means, k = 4)

| Profile | Share | Defining skills |
|---|---|---|
| Python-first | 22% | Python 100%, SQL 77%, Excel 34%, R 32% |
| Excel / reporting-focused | 29% | Excel 100%, SQL 48%, Tableau 28%, Power BI 23% |
| Full technical stack | 22% | Tableau 100%, Python 98%, SQL 91%, R 52%, Power BI 47% |
| SQL + BI / enterprise tools | 28% | SQL 65%, Power BI 31%, Tableau 30%, Azure 12%, Oracle 10%, SAP 8% |

- **Separation is weak.** The silhouette score is about 0.12 for k = 4 (0.11 to 0.14 for every k tested), so skills form overlapping bundles, not clearly separate segments.
- **The grouping is reproducible.** With 30 restarts, k = 4 gave identical clusters across five random seeds (adjusted Rand index 1.0). That shows the algorithm is stable, not that the groups are natural categories.
- **Job titles are only a loose guide to skills.** Data Analyst is 75% of the sample, and its share ranges from 68% (SQL + BI group) to 84% (Python-first group).

## Limitations

- A **2023 snapshot** from one scraper; it is not the whole market and not current.
- **Roles and levels are inferred from job titles** with keyword rules, and some titles (such as a bare "Analyst") cannot be classified.
- **Skills were pre-extracted** by the dataset's author. About 19% of core postings list no skills (24.8% of Business Analyst postings), so those percentages rest on fewer postings.
- **Salary is almost entirely missing** (about 99%), so no salary analysis is included.
- **City analysis covers only about 41% of postings.**
- Results are **descriptive**: they show what postings ask for, not what gets people hired.

## Repository structure

```
data/clean/   jobs_clean.csv, job_skills.csv, job_clusters.csv
notebooks/    Colab notebook(s) with the cleaning and clustering steps
sql/          table definitions, load scripts, analysis queries
dashboard/    dashboard summary image
```

## Reproduce

1. Download `data_jobs.csv` from the Hugging Face link above and filter to `job_country == "India"`.
2. Run the notebook to create the clean tables (or use the CSVs in `data/clean`).
3. In MySQL 8.0, run `sql/00_create_tables.sql`, then `sql/01_load_jobs.sql` and `sql/02_load_job_skills.sql`, then the queries in `sql/03_analysis_queries.sql`.
4. Run the clustering steps (K = 4, `n_init=30`, `random_state=0`).

**Author:** Harshita Bhatnagar
