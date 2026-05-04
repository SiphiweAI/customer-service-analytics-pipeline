# Customer Service Data Pipeline
Loads three CSVs (customers, cases, payments), cleans them in DuckDB, builds a small reporting layer, and answers 10 questions.

## Run

```bash
pip install duckdb pandas
python run.py              # ingest -> staging -> mart
python run.py --analysis   # also print results of all 10 questions
```

Builds `warehouse.duckdb` from scratch each run (fresh build is fine at this data size).

## Layout

```
data/                         raw CSVs
sql/
  stg_customers.sql           dedupe, parse date, normalise region casing
  stg_cases.sql               dedupe, lowercase status, parse timestamps, derive is_closed
  stg_payments.sql            dedupe, parse date/amount, derive is_successful
  mart_customer_summary.sql   per-customer rollup of cases + payments
  analysis/q1..q10.sql        one file per business question
run.py                        orchestrator
submission_notes.md           
README.md
```

## Layers

```
data/*.csv
   ↓  run.py: read_csv into raw_*
raw_customers, raw_cases, raw_payments        (all VARCHAR - preserves messy values)
   ↓  sql/stg_*.sql                           (TRY_CAST, dedupe, normalise)
stg_customers, stg_cases, stg_payments        (typed, with is_closed / is_successful flags)
   ↓  sql/mart_customer_summary.sql
mart_customer_summary  (view)                 (LEFT JOIN keeps orphan customers visible)
   ↓  sql/analysis/q*.sql
answers
```

Q6 and Q7 query `raw_*` directly - they need to find the dirty rows, so they shouldn't pull from already-cleaned staging.