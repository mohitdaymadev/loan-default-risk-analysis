# Tableau Public build guide

Connect to `tableau_extract.csv`.

Calculated field **Bad rate**: `SUM([bad_flag]) / COUNT([bad_flag])`

## Dashboard 1: Overview

- Bar sheet: `duration_label` against Bad rate. Title it "Loan duration".
- Bar sheet: `amount_band` against Bad rate. Title it "Loan amount (CZK)".
- Bar sheet: `balance_band` against Bad rate. Title it "Average balance before loan".
- KPI sheet: record count, event count and the rate.

## Dashboard 2: Risk drivers

- Highlight table: the two factors in `images/risk_heatmap.png`, colored by Bad rate.
- Bar sheet: Payment as share of monthly inflow.
- Bar sheet: Overdraft before loan.
- Bar sheet: Card before loan.

Add filter actions between sheets, then File > Save to Tableau Public and put the link in the main README.
