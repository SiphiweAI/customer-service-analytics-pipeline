-- Q5: Customers with cases but no successful payments.
SELECT customer_id, customer_name, segment, total_cases, total_payments
FROM mart_customer_summary
WHERE total_cases > 0 AND successful_payments = 0
ORDER BY total_cases DESC, customer_id;
