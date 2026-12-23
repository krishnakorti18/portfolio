/*
Monthly Budget vs Actual Expense Analysis
Prepared by Krishna Korti - independent synthetic practice project.
Create both tables, import the two CSV files, then run these queries.
*/
IF OBJECT_ID('dbo.MonthlyBudgets', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.MonthlyBudgets
    (
        budget_month DATE NOT NULL,
        category VARCHAR(40) NOT NULL,
        budget_amount DECIMAL(14,2) NOT NULL,
        CONSTRAINT PK_MonthlyBudgets PRIMARY KEY (budget_month, category),
        CONSTRAINT CK_MonthlyBudgets_Amount CHECK (budget_amount >= 0)
    );
END;
GO

IF OBJECT_ID('dbo.ExpenseTransactions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ExpenseTransactions
    (
        transaction_id VARCHAR(20) NOT NULL PRIMARY KEY,
        transaction_date DATE NOT NULL,
        category VARCHAR(40) NOT NULL,
        description VARCHAR(120) NOT NULL,
        payment_method VARCHAR(30) NOT NULL,
        amount_inr DECIMAL(14,2) NOT NULL,
        CONSTRAINT CK_ExpenseTransactions_Amount CHECK (amount_inr >= 0)
    );
    CREATE INDEX IX_ExpenseTransactions_DateCategory
        ON dbo.ExpenseTransactions(transaction_date, category);
END;
GO

/* Budget versus actual by month and category */
WITH Actuals AS
(
    SELECT
        DATEFROMPARTS(YEAR(transaction_date), MONTH(transaction_date), 1) AS budget_month,
        category,
        SUM(amount_inr) AS actual_expense
    FROM dbo.ExpenseTransactions
    GROUP BY DATEFROMPARTS(YEAR(transaction_date), MONTH(transaction_date), 1), category
)
SELECT
    b.budget_month,
    b.category,
    b.budget_amount,
    COALESCE(a.actual_expense, 0) AS actual_expense,
    COALESCE(a.actual_expense, 0) - b.budget_amount AS variance_inr,
    CAST(100.0 * (COALESCE(a.actual_expense, 0) - b.budget_amount)
        / NULLIF(b.budget_amount, 0) AS DECIMAL(8,2)) AS variance_pct,
    CASE WHEN COALESCE(a.actual_expense, 0) > b.budget_amount
         THEN 'Over Budget' ELSE 'Within Budget' END AS budget_status
FROM dbo.MonthlyBudgets b
LEFT JOIN Actuals a
    ON a.budget_month = b.budget_month
   AND a.category = b.category
ORDER BY b.budget_month, b.category;

/* Monthly totals */
WITH Actuals AS
(
    SELECT
        DATEFROMPARTS(YEAR(transaction_date), MONTH(transaction_date), 1) AS month_start,
        SUM(amount_inr) AS actual_expense
    FROM dbo.ExpenseTransactions
    GROUP BY DATEFROMPARTS(YEAR(transaction_date), MONTH(transaction_date), 1)
),
Budgets AS
(
    SELECT budget_month, SUM(budget_amount) AS budget_amount
    FROM dbo.MonthlyBudgets
    GROUP BY budget_month
)
SELECT
    b.budget_month,
    b.budget_amount,
    COALESCE(a.actual_expense, 0) AS actual_expense,
    COALESCE(a.actual_expense, 0) - b.budget_amount AS variance_inr
FROM Budgets b
LEFT JOIN Actuals a ON a.month_start = b.budget_month
ORDER BY b.budget_month;

/* Category spending mix */
SELECT
    category,
    COUNT(*) AS transaction_count,
    SUM(amount_inr) AS total_expense,
    AVG(amount_inr) AS average_transaction
FROM dbo.ExpenseTransactions
GROUP BY category
ORDER BY total_expense DESC;

/* Payment method split */
SELECT
    payment_method,
    COUNT(*) AS transaction_count,
    SUM(amount_inr) AS total_expense
FROM dbo.ExpenseTransactions
GROUP BY payment_method
ORDER BY total_expense DESC;

/* Data quality checks */
SELECT
    COUNT(*) AS transaction_rows,
    COUNT(DISTINCT transaction_id) AS unique_transaction_ids,
    SUM(CASE WHEN amount_inr < 0 THEN 1 ELSE 0 END) AS negative_amount_rows
FROM dbo.ExpenseTransactions;
