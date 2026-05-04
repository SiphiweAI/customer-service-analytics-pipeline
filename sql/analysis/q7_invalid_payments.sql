-- Q7: Payments that should be flagged as invalid, with the reason.
SELECT payment_id, 'negative amount (' || amount || ', status=' || status || ')' AS reason
FROM raw_payments
WHERE TRY_CAST(amount AS DOUBLE) < 0

UNION ALL
SELECT payment_id, 'missing amount'
FROM raw_payments
WHERE amount IS NULL

UNION ALL
SELECT payment_id, 'unparseable payment_date'
FROM raw_payments
WHERE payment_date IS NOT NULL AND TRY_CAST(payment_date AS DATE) IS NULL

UNION ALL
SELECT payment_id, 'duplicate payment_id'
FROM raw_payments
WHERE payment_id IN (SELECT payment_id FROM raw_payments GROUP BY payment_id HAVING COUNT(*) > 1)

UNION ALL
SELECT payment_id, 'orphan customer_id (' || customer_id || ')'
FROM raw_payments
WHERE customer_id NOT IN (SELECT customer_id FROM raw_customers)

ORDER BY payment_id, reason;
