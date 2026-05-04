-- Dedupe on case_id, parse timestamps, lowercase status, fix team casing.
-- is_closed is the single source of truth for open/closed reporting (status alone
-- is unreliable: casing varies and a few rows have status/closed_at mismatches).
CREATE OR REPLACE TABLE stg_cases AS
WITH dedup AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY case_id ORDER BY rowid) AS rn
    FROM raw_cases
),
parsed AS (
    SELECT
        case_id,
        CAST(customer_id AS INT)            AS customer_id,
        TRY_CAST(opened_at AS TIMESTAMP)    AS opened_at,
        TRY_CAST(closed_at AS TIMESTAMP)    AS closed_at,
        LOWER(TRIM(status))                 AS status,
        LOWER(TRIM(case_type))              AS case_type,
        CASE WHEN TRIM(assigned_team) = '' OR assigned_team IS NULL THEN NULL
             ELSE UPPER(SUBSTR(TRIM(assigned_team), 1, 1))
                  || LOWER(SUBSTR(TRIM(assigned_team), 2))
        END                                 AS assigned_team   -- "ops" -> "Ops"
    FROM dedup
    WHERE rn = 1
)
SELECT
    *,
    (status IN ('closed', 'resolved', 'cancelled')
        OR (closed_at IS NOT NULL AND closed_at >= opened_at)) AS is_closed
FROM parsed;
