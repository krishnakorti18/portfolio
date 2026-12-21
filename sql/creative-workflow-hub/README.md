# Creative Workflow Hub — SQL Server

## Objective
Prepare subscription, user, project, and project-membership data for operational reporting and recurring-revenue analysis.

## Documented work
The portfolio describes a staging-to-final workflow, five core tables, indexes, data-quality checks, and three reporting views. Analysis themes include active subscriptions, monthly recurring revenue (MRR), users, project counts, and project value.

## Tools
Microsoft SQL Server, T-SQL, ETL/staging schemas, and Power BI for downstream reporting.

## SQL topics
Staging/final table preparation, null and duplicate checks, relationship and date consistency, MRR by subscription plan, and reporting views joining user, subscription, plan, and project entities.

## Files
Full SQL scripts, source extracts, and view definitions have not yet been committed here. Add them when available.

## Validation
Check join cardinality before aggregating across one-to-many relationships; otherwise subscription or project values may be double-counted. Use synthetic or anonymised customer/project data only.
