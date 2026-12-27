-- name: kpi
SELECT COUNT(bad_flag) AS total, SUM(bad_flag) AS events, ROUND(100.0*AVG(bad_flag),2) AS rate_pct FROM fact_loans;

-- name: duration
-- Loan duration
SELECT duration_label AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: amount
-- Loan amount (CZK)
SELECT amount_band AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: balance
-- Average balance before loan
SELECT balance_band AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: burden
-- Payment as share of monthly inflow
SELECT burden_band AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: overdraft
-- Overdraft before loan
SELECT overdraft_history AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: card
-- Card before loan
SELECT card_status AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: users
-- Account users
SELECT account_users AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: age
-- Owner age
SELECT age_band AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: gender
-- Owner gender
SELECT gender AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: region
-- Region
SELECT region AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans JOIN dim_district USING (district_id)
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: year
-- Loan year
SELECT substr(loan_date,1,4) AS label, COUNT(bad_flag) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct
FROM fact_loans 
GROUP BY 1 HAVING COUNT(bad_flag) > 0 ORDER BY 1;

-- name: region_rank
WITH r AS (SELECT d.region, d.district_name, COUNT(*) AS loans, SUM(f.bad_flag) AS bad_loans
  FROM fact_loans f JOIN dim_district d USING (district_id) GROUP BY 1,2)
SELECT *, RANK() OVER (PARTITION BY region ORDER BY bad_loans DESC, loans DESC) AS rank_in_region
FROM r ORDER BY region, rank_in_region;

-- name: portfolio_growth
WITH y AS (SELECT substr(loan_date,1,4) AS year, COUNT(*) AS loans, SUM(amount) AS amount FROM fact_loans GROUP BY 1)
SELECT *, SUM(amount) OVER (ORDER BY year) AS running_amount FROM y;

-- name: status
SELECT status, COUNT(*) AS loans, ROUND(SUM(amount),0) AS amount FROM fact_loans GROUP BY status ORDER BY status;

-- name: risk_combo
SELECT burden_band, balance_band, COUNT(*) AS total, SUM(bad_flag) AS events,
  ROUND(100.0*AVG(bad_flag),1) AS rate_pct FROM fact_loans GROUP BY 1,2 ORDER BY 1,2;
