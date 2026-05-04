-- Dedupe on customer_id (1 dup found), parse date, fix region casing.
CREATE OR REPLACE TABLE stg_customers AS
WITH dedup AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY rowid) AS rn
    FROM raw_customers
)
SELECT
    CAST(customer_id AS INT)            AS customer_id,
    NULLIF(TRIM(customer_name), '')     AS customer_name,
    -- Title-case region: "north" and "North" both become "North"
    UPPER(SUBSTR(TRIM(region), 1, 1)) || LOWER(SUBSTR(TRIM(region), 2)) AS region,
    TRIM(segment)                       AS segment,
    TRY_CAST(signup_date AS DATE)       AS signup_date    -- "not_a_date" -> NULL
FROM dedup
WHERE rn = 1;
