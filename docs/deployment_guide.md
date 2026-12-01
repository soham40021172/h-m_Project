# H&M Customer Retention & Purchase Intelligence
# Deployment Guide

## 1. Purpose

This document describes the deployment sequence for the H&M Customer Retention & Purchase Intelligence project using PostgreSQL.

The database follows a layered architecture:

- **Staging:** Raw source data ingestion and validation.
- **Warehouse:** Dimensional modelling using dimension and fact tables.
- **Reporting:** Views and materialized views for business reporting.

## 2. Prerequisites

Before deployment, ensure that:

- PostgreSQL is installed and running.
- The project database has been created.
- The three source CSV files are available locally.
- The SQL project files are available.
- The user has permission to create schemas, tables, indexes and materialized views.

Source datasets:

- `articles.csv`
- `customers.csv`
- `transactions_train.csv`

Raw source files must not be committed to the public GitHub repository.

## 3. Database schemas

Create the required schemas:

```sql
CREATE SCHEMA staging;
CREATE SCHEMA warehouse;
CREATE SCHEMA reporting;
```

The schemas separate ingestion, warehouse transformations and reporting logic.

## 4. Deployment sequence

### Phase 1: Staging layer

1. Create staging tables.
2. Load the three source CSV datasets.
3. Validate data types, missing values and key fields.
4. Check referential integrity between transactions, customers and articles.
5. Investigate repeated transaction combinations without automatically deleting records.

All original transaction records are preserved. The source dataset does not contain a unique transaction identifier, so the warehouse-generated fact key must not be interpreted as a source transaction ID.

### Phase 2: Warehouse layer

Execute the scripts in this order:

| Order | SQL file | Purpose |
|---|---|---|
| 1 | `create_dimensions.sql` | Create four dimension tables |
| 2 | `create_fact_transactions.sql` | Create the fact table |
| 3 | `load_dim_customer.sql` | Load customer dimension |
| 4 | `load_dim_article.sql` | Load article dimension |
| 5 | `load_dim_date.sql` | Load date dimension |
| 6 | `load_dim_sales_channel.sql` | Load sales channel dimension |
| 7 | `load_fact_transactions.sql` | Load transaction records |

After loading, validate:

- Dimension row counts.
- Fact table row count.
- Primary key uniqueness.
- Foreign key integrity.
- Source-to-warehouse row-count reconciliation.
- Normalized price totals and boundaries.

The fact table grain is one row per source staging transaction record.

### Phase 3: Reporting layer

Execute reporting scripts in dependency order:

| Order | SQL file | Object |
|---|---|---|
| 1 | `customer_purchase_summary.sql` | Customer purchase summary view |
| 2 | `create_customer_purchase_summary_mv.sql` | Customer summary materialized view |
| 3 | `customer_overview.sql` | Customer overview view |
| 4 | `customer_retention_monthly.sql` | Monthly retention materialized view |
| 5 | `category_preferences.sql` | Category preferences materialized view |
| 6 | `channel_overview.sql` | Channel overview materialized view |

The materialized views have unique indexes to support efficient lookups and concurrent refreshes.

## 5. Materialized view refresh strategy

Materialized views do not automatically update when underlying data changes.

After loading new warehouse data, refresh them in dependency order:

```sql
REFRESH MATERIALIZED VIEW
reporting.customer_purchase_summary_mv;

REFRESH MATERIALIZED VIEW
reporting.customer_retention_monthly;

REFRESH MATERIALIZED VIEW
reporting.category_preferences;

REFRESH MATERIALIZED VIEW
reporting.channel_overview;
```

Update statistics after refreshing:

```sql
ANALYZE reporting.customer_purchase_summary_mv;
ANALYZE reporting.customer_retention_monthly;
ANALYZE reporting.category_preferences;
ANALYZE reporting.channel_overview;
```

`customer_overview` is an ordinary view and does not require refreshing.

For subsequent refreshes, `REFRESH MATERIALIZED VIEW CONCURRENTLY` can be used where appropriate because the required unique indexes exist. The materialized view must already be populated.

## 6. Important analytical definitions

| Metric | Definition |
|---|---|
| Purchase record count | Number of source transaction rows |
| Purchase date count | Number of distinct purchase dates |
| One-time purchaser | Customer with one distinct purchase date |
| Repeat purchaser | Customer with more than one distinct purchase date |
| Cohort retention | Percentage of cohort customers active in a particular calendar month |
| Category penetration | Percentage of customers in a group who purchased from a category |
| Normalized price | Original normalized dataset price, not INR revenue |

## 7. Data limitations

- The source dataset does not provide a unique transaction ID.
- Repeated transaction combinations are preserved rather than assumed to be accidental duplicates.
- Normalized prices must not be represented as INR revenue or profit.
- The dataset does not provide marketing campaign exposure, acquisition costs or profit margins.
- Retention analysis is descriptive and does not establish causation.
- First observed purchase dates are not necessarily customers' actual first-ever purchase dates.

## 8. Deployment validation

After deployment, verify:

1. All three schemas exist.
2. All five warehouse tables exist.
3. Dimension and fact row counts reconcile with source data.
4. All six reporting objects exist.
5. All four materialized views have their expected unique indexes.
6. Reporting queries return expected results.
7. Materialized view refreshes complete successfully.

A lightweight test database with controlled sample records can validate SQL logic and dependencies. It does not replace full production-data reconciliation or performance testing.

## 9. Backup and recovery

Create a PostgreSQL backup before major warehouse reloads or structural changes.

A successful backup archive listing verifies archive readability and metadata, but a restore test is required to establish recoverability.

Keep backup files separate from the only copy of the production database where possible.

## 10. Current deployment status

The reporting layer has been tested in `hm_analytics_test` using a controlled sample dataset.

Verified:

- Warehouse table creation.
- Dimension and fact data insertion.
- Customer purchase summary.
- Customer overview.
- Monthly cohort retention.
- Category preferences.
- Channel overview.
- Materialized view indexes.

Full clean deployment from raw CSV ingestion through reporting, production-scale performance and full-data reconciliation remain separate validation tasks.