-- Q10: Customer IDs in cases or payments but missing from customers.csv.
SELECT DISTINCT customer_id, 'cases' AS seen_in
FROM stg_cases
WHERE customer_id NOT IN (SELECT customer_id FROM stg_customers)

UNION

SELECT DISTINCT customer_id, 'payments'
FROM stg_payments
WHERE customer_id NOT IN (SELECT customer_id FROM stg_customers)

ORDER BY customer_id, seen_in;
