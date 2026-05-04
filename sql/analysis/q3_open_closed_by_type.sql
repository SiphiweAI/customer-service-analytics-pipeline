-- Q3: Open vs closed by case type. Uses the derived is_closed flag.
SELECT
    case_type,
    SUM(CASE WHEN is_closed THEN 0 ELSE 1 END) AS open_cases,
    SUM(CASE WHEN is_closed THEN 1 ELSE 0 END) AS closed_cases,
    COUNT(*)                                   AS total
FROM stg_cases
GROUP BY case_type
ORDER BY total DESC;
