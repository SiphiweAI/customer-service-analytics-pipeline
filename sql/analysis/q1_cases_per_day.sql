-- Q1: Cases opened per day. Excludes the 2 cases with unparseable opened_at.
SELECT CAST(opened_at AS DATE) AS day, COUNT(*) AS cases_opened
FROM stg_cases
WHERE opened_at IS NOT NULL
GROUP BY day
ORDER BY day;
