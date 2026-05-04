-- Q2: Avg case resolution time by team. Only closed cases with both timestamps,
-- closed_at >= opened_at, and a known team.
SELECT
    assigned_team,
    COUNT(*)                                                AS closed_cases,
    ROUND(AVG(DATE_DIFF('hour', opened_at, closed_at)), 2)  AS avg_hours,
    ROUND(AVG(DATE_DIFF('hour', opened_at, closed_at)) / 24.0, 2) AS avg_days
FROM stg_cases
WHERE assigned_team IS NOT NULL
  AND opened_at IS NOT NULL
  AND closed_at IS NOT NULL
  AND closed_at >= opened_at
GROUP BY assigned_team
ORDER BY avg_hours;
