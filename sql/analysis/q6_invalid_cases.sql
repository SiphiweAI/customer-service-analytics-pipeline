-- Q6: Cases that should be flagged as invalid, with the reason.
-- One row per case-issue pair (a case with multiple issues appears multiple times).
SELECT case_id, 'unparseable opened_at' AS reason
FROM raw_cases
WHERE opened_at IS NOT NULL AND TRY_CAST(opened_at AS TIMESTAMP) IS NULL

UNION ALL
SELECT case_id, 'closed_at before opened_at'
FROM raw_cases
WHERE TRY_CAST(closed_at AS TIMESTAMP) < TRY_CAST(opened_at AS TIMESTAMP)

UNION ALL
SELECT case_id, 'duplicate case_id'
FROM raw_cases
WHERE case_id IN (SELECT case_id FROM raw_cases GROUP BY case_id HAVING COUNT(*) > 1)

UNION ALL
SELECT case_id, 'orphan customer_id (' || customer_id || ')'
FROM raw_cases
WHERE customer_id NOT IN (SELECT customer_id FROM raw_customers)

ORDER BY case_id, reason;
