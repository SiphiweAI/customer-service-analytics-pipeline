-- Q4: Total successful payment amount per customer.
SELECT customer_id, customer_name, total_successful_amount
FROM mart_customer_summary
WHERE successful_payments > 0
ORDER BY total_successful_amount DESC;
