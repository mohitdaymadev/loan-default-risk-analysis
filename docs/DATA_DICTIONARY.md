# Data dictionary

## dim_district

| Column | Type | Example |
|---|---|---|
| district_id | Number | 1 |
| district_name | Text / date | Hl.m. Praha |
| region | Text / date | Prague |
| avg_salary | Number | 12541 |

## fact_loans

| Column | Type | Example |
|---|---|---|
| loan_id | Number | 4959 |
| account_id | Number | 2 |
| district_id | Number | 1 |
| loan_date | Text / date | 1994-01-05 |
| amount | Number | 80952.0 |
| duration_months | Number | 24 |
| monthly_payment | Number | 3373.0 |
| status | Text / date | A |
| bad_flag | Number | 0 |
| gender | Text / date | Male |
| age_band | Text / date | 40-49 |
| amount_band | Text / date | 1. Under 100K |
| duration_label | Text / date | 24 months |
| account_users | Text / date | Two users |
| card_status | Text / date | No card |
| balance_band | Text / date | 2. 30K-45K |
| burden_band | Text / date | 2. 15-25% |
| overdraft_history | Text / date | Never negative |

## fact_account_month

| Column | Type | Example |
|---|---|---|
| account_id | Number | 1 |
| month_start | Text / date | 1995-03-01 |
| inflow | Number | 1000.0 |
| outflow | Number | 0.0 |
| avg_balance | Number | 1000.0 |
| transactions | Number | 1 |
