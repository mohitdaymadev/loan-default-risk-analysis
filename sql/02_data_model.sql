-- Status: A finished and repaid, B finished unpaid, C running and on time, D running in debt. Bad loan = B or D.
CREATE INDEX IF NOT EXISTS ix_t ON trans(account_id, date);

DROP TABLE IF EXISTS dim_district;
CREATE TABLE dim_district AS
SELECT CAST(A1 AS INTEGER) AS district_id, A2 AS district_name, A3 AS region,
       CAST(A11 AS INTEGER) AS avg_salary FROM district;

-- One row per account and month
DROP TABLE IF EXISTS fact_account_month;
CREATE TABLE fact_account_month AS
SELECT CAST(account_id AS INTEGER) AS account_id,
  '19'||substr(date,1,2)||'-'||substr(date,3,2)||'-01' AS month_start,
  ROUND(SUM(CASE WHEN type = 'PRIJEM' THEN CAST(amount AS REAL) ELSE 0 END),0) AS inflow,
  ROUND(SUM(CASE WHEN type <> 'PRIJEM' THEN CAST(amount AS REAL) ELSE 0 END),0) AS outflow,
  ROUND(AVG(CAST(balance AS REAL)),0) AS avg_balance,
  COUNT(*) AS transactions
FROM trans GROUP BY 1,2;

-- Behaviour BEFORE the loan date only, so nothing from after approval leaks into the features
DROP TABLE IF EXISTS loan_behaviour;
CREATE TABLE loan_behaviour AS
SELECT l.loan_id,
  AVG(CAST(t.balance AS REAL)) AS avg_balance_before,
  MIN(CAST(t.balance AS REAL)) AS min_balance_before,
  SUM(CASE WHEN t.type='PRIJEM' THEN CAST(t.amount AS REAL) ELSE 0 END)
    / COUNT(DISTINCT substr(t.date,1,4)) AS monthly_inflow
FROM loan l JOIN trans t ON t.account_id = l.account_id AND t.date < l.date
GROUP BY l.loan_id;

DROP TABLE IF EXISTS fact_loans;
CREATE TABLE fact_loans AS
WITH base AS (
  SELECT l.*, c.birth_number, a.district_id,
    '19'||substr(l.date,1,2)||'-'||substr(l.date,3,2)||'-'||substr(l.date,5,2) AS loan_date,
    (SELECT COUNT(*) FROM disposition x WHERE x.account_id = l.account_id) AS users,
    (SELECT COUNT(*) FROM card k WHERE k.disp_id = d.disp_id AND substr(k.issued,1,6) < l.date) AS cards
  FROM loan l
  JOIN account a ON a.account_id = l.account_id
  JOIN disposition d ON d.account_id = l.account_id AND d.type = 'OWNER'
  JOIN client c ON c.client_id = d.client_id),
f AS (
  SELECT b.*, h.avg_balance_before, h.min_balance_before, h.monthly_inflow,
    CAST(substr(b.loan_date,1,4) AS INTEGER) - (1900 + CAST(substr(b.birth_number,1,2) AS INTEGER)) AS age,
    CAST(b.payments AS REAL) / NULLIF(h.monthly_inflow,0) AS burden
  FROM base b LEFT JOIN loan_behaviour h ON h.loan_id = b.loan_id)
SELECT CAST(loan_id AS INTEGER) AS loan_id, CAST(account_id AS INTEGER) AS account_id,
  CAST(district_id AS INTEGER) AS district_id, loan_date,
  CAST(amount AS REAL) AS amount, CAST(duration AS INTEGER) AS duration_months,
  CAST(payments AS REAL) AS monthly_payment, status,
  CASE WHEN status IN ('B','D') THEN 1 ELSE 0 END AS bad_flag,
  CASE WHEN CAST(substr(birth_number,3,2) AS INTEGER) > 50 THEN 'Female' ELSE 'Male' END AS gender,
  CASE WHEN age < 30 THEN '29 and under' WHEN age < 40 THEN '30-39' WHEN age < 50 THEN '40-49' ELSE '50+' END AS age_band,
  CASE WHEN CAST(amount AS REAL) < 100000 THEN '1. Under 100K' WHEN CAST(amount AS REAL) < 200000 THEN '2. 100K-200K'
       WHEN CAST(amount AS REAL) < 300000 THEN '3. 200K-300K' ELSE '4. 300K+' END AS amount_band,
  printf('%02d months', CAST(duration AS INTEGER)) AS duration_label,
  CASE WHEN users > 1 THEN 'Two users' ELSE 'Owner only' END AS account_users,
  CASE WHEN cards > 0 THEN 'Has card' ELSE 'No card' END AS card_status,
  CASE WHEN avg_balance_before < 30000 THEN '1. Under 30K' WHEN avg_balance_before < 45000 THEN '2. 30K-45K'
       WHEN avg_balance_before < 60000 THEN '3. 45K-60K' ELSE '4. 60K+' END AS balance_band,
  CASE WHEN burden < 0.15 THEN '1. Under 15%' WHEN burden < 0.25 THEN '2. 15-25%'
       WHEN burden < 0.40 THEN '3. 25-40%' ELSE '4. 40%+' END AS burden_band,
  CASE WHEN min_balance_before < 0 THEN 'Went negative' ELSE 'Never negative' END AS overdraft_history
FROM f;
