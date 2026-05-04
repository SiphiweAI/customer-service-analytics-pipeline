-- Q9: Top 5 customers by total successful payment value.
SELECT customer_id, customer_name, segment, total_successful_amount
FROM mart_customer_summary
WHERE successful_payments > 0
ORDER BY total_successful_amount DESC
LIMIT 5;
