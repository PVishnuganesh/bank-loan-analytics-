# Bank Loan Analytics

## Objective
Analyse bank loan data to track lending performance, repayments and borrower patterns.

## Tools
SQL, Excel, Power BI, Tableau

## Dataset
39,717 loan applications issued from 2007 to 2011. The dataset is not included in this repository.

## Key Metrics
| Metric                             |     Value       |
| Total loan applications            |     39,717      |
| Total loan amount                  |     $445.60M    |
| Total funded amount                |     $434.81M    |
| Total amount received              |     $482.70M    |
| Average interest rate              |     12.02%      |
| Average DTI                        |     13.32%      |
| Fully paid loans                   |     82.96%      |

## Key Findings
- Loan amount grew from $2.2M in 2007 to $260.5M in 2011.
- Debt consolidation was the largest loan purpose at $236.6M, about 53% of the total loan amount.
- Verified and source-verified borrowers made 68.19% ($329.16M) of total payments.
- California had the most loan applications (7,099), followed by New York (3,812) and Florida (2,866).

## SQL Analysis
[Bank_Analytics_Project.sql](Bank_Analytics_Project.sql) combines two tables into one view and covers:
- KPI summary
- Year-wise loan amount
- Grade and sub-grade wise revolving balance
- Payments by verification status
- Loan status by state and last credit pull year
- Payments by home ownership and last payment year

## Dashboards

### Power BI
![Power BI dashboard](powerbi_dashboard.png)

### Tableau
![Tableau dashboard](tableau_dashboard.png)

### Excel
![Excel dashboard](excel_dashboard.png)
