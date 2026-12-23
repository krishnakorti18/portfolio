# Monthly Budget vs Actual Expense Analysis | SQL + Python

**Prepared by:** Krishna Korti  
**Project type:** Independent portfolio practice project  
**Dataset:** Simulated household budget and transactions in INR

## Business objective
Compare monthly planned budgets with actual simulated expenses, identify overspending by category, and review monthly spending patterns.

## Tools
Python, Pandas, NumPy, Microsoft SQL Server, T-SQL.

## Files
- `generate_data.py` — generates synthetic monthly budgets and expense transactions.
- `analyse_budget.py` — calculates budget variances and summary outputs with Pandas.
- `budget_analysis.sql` — SQL Server table definitions and analysis queries.
- `requirements.txt` — Python dependencies.
- `data/` and `reports/` — created locally and excluded from Git.

## Run locally
1. Install dependencies: `python -m pip install -r requirements.txt`.
2. Generate data: `python generate_data.py`.
3. Run Python analysis: `python analyse_budget.py`.
4. In SSMS, execute the table definitions in `budget_analysis.sql`.
5. Import `data/monthly_budgets.csv` into `dbo.MonthlyBudgets`.
6. Import `data/expense_transactions.csv` into `dbo.ExpenseTransactions`.
7. Run the SQL analysis queries.

## Metric definitions
- Actual expense = sum of transaction amount for each month and category.
- Budget variance = actual expense − planned budget.
- Variance percentage = (actual − budget) / budget × 100.
- Positive variance indicates actual expenses exceeded the planned budget.

## Analysis questions
Which categories exceed budget most often? How does total spending change month to month? What is the variance by category? Which categories account for the largest share of the simulated expense total?

## Limitations
All budgets, dates, categories, and transaction amounts are generated for demonstration. This is not personal financial data, financial advice, or a recommendation. The dataset excludes many real-world complications such as reimbursements, transfers, credit-card statement timing, and irregular one-off expenses.

**Attribution:** Independent practice project prepared for Krishna Korti. Not client work and not part of Nielsen Sports employment.
