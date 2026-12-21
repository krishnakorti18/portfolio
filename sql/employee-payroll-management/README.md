# Employee & Payroll Management System

## Overview
A relational SQL Server project for analysing employee records, departments, job roles, salaries, attendance, leave, payroll, deductions, bonuses, and performance reviews.

## Data model
The supplied schema defines 11 related tables:
- Departments
- JobRoles
- Employees
- Salaries
- LeaveTypes
- LeaveRequests
- Attendance
- PerformanceReviews
- Payroll
- Deductions
- Bonuses

Primary keys, foreign keys, unique constraints, check constraints, defaults, and indexes are used to support data integrity and common reporting queries.

## Technology
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- T-SQL
- Power BI (dashboard layer described in the portfolio deck)

## Included source
- [Employee_Payroll_Management.sql](Employee_Payroll_Management.sql) — schema creation and index definitions.

The SQL file is the schema/setup script. Data-loading scripts and source CSVs are separate and are not included in this commit.

## Analysis scope
The project supports department and role analysis, employee status reporting, payroll-period analysis, attendance and leave tracking, bonus and deduction analysis, and performance review reporting.

## Run
1. Open the SQL file in SSMS.
2. Review the database name and target SQL Server instance.
3. Execute the script in a development environment.
4. Load the project CSV data separately, then build reporting queries and connect Power BI.

## Important notes
- The script creates a database named `EmployeePayrollDB`; update the database name if needed.
- The project portfolio describes a larger loaded dataset. The committed SQL file defines the 11-table schema and does not itself load the full dataset.
- Use synthetic or anonymised data only. Do not publish real employee names, phone numbers, emails, salary records, or employer-confidential information.
