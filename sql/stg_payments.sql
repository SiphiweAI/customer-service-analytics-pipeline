-- Dedupe on payment_id, parse date and amount, lowercase status.
-- is_successful = status='success' AND amount > 0. Negative amounts marked
-- "success" exist in the data and look like sign errors / mis-categorised refunds.
CREATE OR REPLACE TABLE stg_payments AS
WITH dedup AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY payment_id ORDER BY rowid) AS rn
    FROM raw_payments
)
SELECT
    payment_id,
    CAST(customer_id AS INT)            AS customer_id,
    TRY_CAST(payment_date AS DATE)      AS payment_date,
    TRY_CAST(amount AS DOUBLE)          AS amount,
    LOWER(TRIM(status))                 AS status,
    (LOWER(TRIM(status)) = 'success'
        AND TRY_CAST(amount AS DOUBLE) > 0) AS is_successful
FROM dedup
WHERE rn = 1;
