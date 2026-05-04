-- Customer-level rollup. UNION the customer_ids across all sources so orphan
-- customers (in cases or payments but not in customers.csv) still appear.
CREATE OR REPLACE VIEW mart_customer_summary AS
WITH all_ids AS (
    SELECT customer_id FROM stg_customers
    UNION SELECT customer_id FROM stg_cases
    UNION SELECT customer_id FROM stg_payments
),
case_agg AS (
    SELECT
        customer_id,
        COUNT(*)                                              AS total_cases,
        SUM(CASE WHEN is_closed THEN 1 ELSE 0 END)            AS closed_cases,
        SUM(CASE WHEN NOT is_closed THEN 1 ELSE 0 END)        AS open_cases,
        SUM(CASE WHEN case_type = 'complaint' THEN 1 ELSE 0 END) AS complaint_cases
    FROM stg_cases
    GROUP BY customer_id
),
pay_agg AS (
    SELECT
        customer_id,
        COUNT(*)                                              AS total_payments,
        SUM(CASE WHEN is_successful THEN 1 ELSE 0 END)        AS successful_payments,
        COALESCE(SUM(CASE WHEN is_successful THEN amount END), 0) AS total_successful_amount
    FROM stg_payments
    GROUP BY customer_id
)
SELECT
    a.customer_id,
    c.customer_name,
    c.region,
    c.segment,
    c.customer_id IS NOT NULL                       AS in_customer_master,
    COALESCE(ca.total_cases, 0)                     AS total_cases,
    COALESCE(ca.open_cases, 0)                      AS open_cases,
    COALESCE(ca.closed_cases, 0)                    AS closed_cases,
    COALESCE(ca.complaint_cases, 0)                 AS complaint_cases,
    COALESCE(pa.total_payments, 0)                  AS total_payments,
    COALESCE(pa.successful_payments, 0)             AS successful_payments,
    COALESCE(pa.total_successful_amount, 0)         AS total_successful_amount
FROM all_ids a
LEFT JOIN stg_customers c USING (customer_id)
LEFT JOIN case_agg     ca USING (customer_id)
LEFT JOIN pay_agg      pa USING (customer_id);
