![Loan Default Risk Analysis](images/banner.png)

**Who is likely to miss repayments, and what can a bank check before lending?**

[Problem](#business-problem) · [Insights](#key-insights) · [Dashboards](#dashboards) · [SQL](#sql-highlight) · [Actions](#recommendations) · [Run it](#how-to-reproduce)

## Business problem
- Which loan and account features go with higher default?
- Does behaviour before the loan give a warning?
- Where should manual review focus?

## Results at a glance
| Loans analyzed | Bad loans | Bad rate |
|---|---|---|
| 682 | 76 | 11.1% |

## Dataset
Anonymised Czech bank data, 1993-1998, released for the PKDD’99 Discovery Challenge. Raw copy: https://github.com/caionormando/berka-financial-data-set

| Table | Rows | Contents |
|---|---|---|
| `loan` | 682 | Loan amount, term, payment, status |
| `account` | 4,500 | Account and branch district |
| `client` | 5,369 | Birth number and district |
| `disposition` | 5,369 | Links clients to accounts |
| `district` | 77 | Regional demographics |
| `card` | 892 | Issued cards |
| `trans` | 1,056,320 | All transactions (download separately) |

Bad loan means status B (finished, unpaid) or D (running, in debt). Features use only transactions dated before the loan. See the [data dictionary](docs/DATA_DICTIONARY.md).

## Workflow
![Workflow](images/workflow.png)

## Data model
![Data model](images/data_model.png)

## Key insights
![Key insights](images/key_insights.png)

## Where risk combines
![Heatmap](images/risk_heatmap.png)

## Dashboards
> The dashboard images are design previews generated from the project data.

### 1. Portfolio Overview
![Portfolio Overview](images/dashboard_1.png)

### 2. Loan Characteristics
![Loan Characteristics](images/dashboard_2.png)

### 3. Warning Signs Before the Loan
![Warning Signs Before the Loan](images/dashboard_3.png)

### 4. Customer Profile
![Customer Profile](images/dashboard_4.png)

## SQL highlight
```sql
WITH r AS (SELECT d.region, d.district_name, COUNT(*) AS loans, SUM(f.bad_flag) AS bad_loans
  FROM fact_loans f JOIN dim_district d USING (district_id) GROUP BY 1,2)
SELECT *, RANK() OVER (PARTITION BY region ORDER BY bad_loans DESC, loans DESC) AS rank_in_region
FROM r ORDER BY region, rank_in_region;
```

## Recommendations
![Action plan](images/action_plan.png)

1. **Screen overdrafts:** Send any account with a negative balance history to manual review.
2. **Check affordability:** Review loans where the payment exceeds 25% of monthly inflow.
3. **Size with care:** Apply extra checks to loans above 200K CZK.
4. **Monitor early:** Track balances on running loans and contact borrowers early.

## Excel workbook
`excel/loan-default-risk-analysis.xlsx` holds a summary of rate gaps, factor breakdowns with charts, a risk matrix and a what-if scenario with editable assumptions.

## Limitations
- Small number of loans (682), so some groups are tiny.
- Status C and D loans were still running, and recent loans had less time to go wrong.
- Zero bad loans among card holders and two-user accounts may reflect bank rules, not lower risk.
- 1990s data from one bank. Associations only.

## How to reproduce
1. In [DB Browser for SQLite](https://sqlitebrowser.org), import every CSV in `data/` as a table with the same name (column names in first line).
Also import `trans.asc` from the source link (separator `;`) as a table named `trans`.
2. Run the files in `sql/` in order, writing changes after script 02.
3. Follow [the Power BI guide](powerbi/BUILD_GUIDE.md) and [the Tableau guide](tableau/BUILD_GUIDE.md).

## Repository structure
```
├── data/        source tables
├── sql/         quality checks, data model, analysis
├── excel/       KPI workbook and scenario
├── powerbi/     model tables, DAX, theme, guide
├── tableau/     extract and guide
├── images/      banner, diagrams, previews
└── docs/        data dictionary
```

## Data credit
PKDD’99 Czech financial dataset, published for research and education.
