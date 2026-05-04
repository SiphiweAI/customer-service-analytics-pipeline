-- Q8: Customer segment with the most complaints. Cases for orphan customers
-- (no segment) bucket as "Unknown" rather than disappear.
SELECT
    COALESCE(c.segment, 'Unknown') AS segment,
    COUNT(*) AS complaint_count
FROM stg_cases ca
LEFT JOIN stg_customers c USING (customer_id)
WHERE ca.case_type = 'complaint'
GROUP BY 1
ORDER BY complaint_count DESC;
