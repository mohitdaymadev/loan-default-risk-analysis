# Power BI report build guide

1. Get data > Text/CSV and load every file in `data/`. Apply `theme.json` (View > Themes > Browse).
2. Create the relationships below (one to many, single direction).
   - `dim_district` to `fact_loans` on district_id
   - `fact_loans` to `fact_account_month` on account_id
3. Create each measure in `measures.dax`. Format % measures as percentages.
4. Build four pages to match `../images/dashboard_1.png` to `dashboard_4.png`.

## Page 1: Portfolio Overview

Cards: Loans, Bad loans, Bad rate, Amount lent

| Visual | Type | Field |
|---|---|---|
| Loans by status | Donut | status |
| Loans issued per year | Clustered column | loan_date (year) |
| Bad rate by region | Clustered bar | region |
| Bad rate by duration | Clustered bar | duration_label |

## Page 2: Loan Characteristics

Cards: Bad rate, 300K+, Bad rate, under 100K, Owner only, Two users

| Visual | Type | Field |
|---|---|---|
| Bad rate by amount (CZK) | Clustered column | amount_band |
| Loans by amount | Clustered column | amount_band |
| Bad rate by account users | Clustered bar | account_users |
| Bad rate by card before loan | Clustered bar | card_status |

## Page 3: Warning Signs Before the Loan

Cards: Had been overdrawn, Never overdrawn, Payment 40%+ of inflow, Balance under 30K

| Visual | Type | Field |
|---|---|---|
| Bad rate by payment burden | Clustered column | burden_band |
| Bad rate by average balance | Clustered column | balance_band |
| Bad rate by overdraft history | Clustered bar | overdraft_history |
| Burden x balance (bad rate %) | Matrix | the two bands in the title |

## Page 4: Customer Profile

Cards: Loans, Bad loans, Bad rate, Districts

| Visual | Type | Field |
|---|---|---|
| Bad rate by owner age | Clustered column | age_band |
| Bad rate by gender | Clustered column | gender |
| Loans by age | Clustered column | age_band |
| Bad rate by loan year | Clustered column | substr(loan_date,1,4) |

Where a field is written as a SQL expression, create it as a column first. Save as `loan-default-risk-analysis.pbix`.
