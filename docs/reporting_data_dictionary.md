# Reporting Layer — Data Dictionary

## Project

**H&M Customer Retention & Purchase Intelligence**

## Purpose

The reporting layer provides prepared datasets for business analysis and Tableau dashboards.

It separates reporting logic from visualization logic using PostgreSQL views and materialized views. These objects transform warehouse data into customer, retention, category, and channel-level metrics.

---

## 1. Customer Purchase Summary — Base View

**Object:** `reporting.customer_purchase_summary`  
**Type:** View

**Purpose:** Calculates customer-level purchase metrics directly from the warehouse fact and dimension tables. This view provides the underlying aggregation logic for the customer purchase summary materialized view.

| Column | Description |
|---|---|
| customer_key | Warehouse customer identifier |
| customer_id | Source customer identifier |
| first_purchase_date | First observed purchase date |
| last_purchase_date | Last observed purchase date |
| purchase_record_count | Number of source purchase records |
| purchase_date_count | Number of distinct purchase dates |
| total_normalized_price | Sum of normalized prices |
| average_normalized_price | Average normalized price per record |

**Limitation:** Purchase record count is not order count. Normalized price is not INR revenue.

## 2. Customer Purchase Summary — Materialized View

**Object:** `reporting.customer_purchase_summary_mv`  
**Type:** Materialized View

**Purpose:** Stores the precomputed customer-level purchase summary for efficient downstream reporting and analysis.

| Column | Description |
|---|---|
| customer_key | Warehouse customer identifier |
| customer_id | Source customer identifier |
| first_purchase_date | First observed purchase date |
| last_purchase_date | Last observed purchase date |
| purchase_record_count | Number of source purchase records |
| purchase_date_count | Number of distinct purchase dates |
| total_normalized_price | Sum of normalized prices |
| average_normalized_price | Average normalized price per record |

**Limitation:** Purchase record count is not order count. Normalized price is not INR revenue. The materialized view contains only customers with recorded purchases.

## 3. Customer Overview

**Object:** `reporting.customer_overview`  
**Type:** View

**Purpose:** Provides overall customer KPIs using the customer purchase summary materialized view.

| Metric | Description |
|---|---|
| total_customers | Customers with recorded purchases |
| one_time_customers | Customers with one distinct purchase date |
| repeat_customers | Customers with multiple distinct purchase dates |
| repeat_customer_percentage | Percentage of purchasing customers classified as repeat |
| avg_purchase_dates_per_customer | Average distinct purchase dates per customer |
| avg_normalized_value_per_customer | Average accumulated normalized price per customer |
| avg_normalized_value_per_purchase_date | Average customer-level normalized value per distinct purchase date |

**Limitation:** Repeat classification covers the full observed dataset period, not a fixed retention window. One-time customers are not necessarily lost customers.

## 4. Monthly Customer Retention

**Object:** `reporting.customer_retention_monthly`  
**Type:** Materialized View

**Purpose:** Measures monthly purchasing activity by first-observed-purchase cohort.

| Column | Description |
|---|---|
| cohort_month | Month of first observed purchase |
| cohort_index | Number of calendar months since cohort month |
| cohort_customers | Number of customers in the cohort |
| active_customers | Cohort customers with a purchase in the activity month |
| retention_percentage | Active customers divided by original cohort size, multiplied by 100 |

**Limitation:**
- Customers may skip months and return later.
- This measures monthly purchasing activity, not continuous retention.
- First observed purchase is not necessarily the customer's first-ever purchase.
- The first and final dataset months are partial months, which affects cohort comparisons.
- Newer cohorts have fewer observable months than older cohorts.

## 5. Category Preferences

**Object:** `reporting.category_preferences`  
**Type:** Materialized View

**Purpose:** Compares product category purchasing patterns between one-time and repeat purchasers.

| Column | Description |
|---|---|
| customer_type | One-time or Repeat |
| product_group_name | Product category |
| group_customers | Total customers in the customer group |
| category_customers | Customers who purchased at least one record in the category |
| category_penetration_percentage | Category customers divided by group customers |
| customer_weighted_category_mix_percentage | Average customer-level category record share, including non-buyers as zero |

**Limitation:**
- Repeat customers have more opportunities to purchase different categories.
- Higher category penetration does not necessarily indicate stronger preference.
- Category differences are descriptive and do not establish causation.
- Small rounding differences may cause category mix percentages to total slightly below or above 100%.

## 6. Channel Overview

**Object:** `reporting.channel_overview`  
**Type:** Materialized View

**Purpose:** Compares purchasing activity across the two source sales channels.

| Column | Description |
|---|---|
| channel_key | Warehouse sales channel key |
| sales_channel_id | Source channel identifier |
| channel_name | Neutral channel label |
| purchase_record_count | Number of source purchase records |
| unique_customers | Distinct customers using the channel |
| avg_normalized_price_per_record | Average normalized price per record |
| purchase_record_share_percentage | Channel purchase records divided by total purchase records |

**Limitation:**
- Channel names are not authoritatively documented, so neutral labels are used.
- Customers may use both channels, meaning channel-level customer counts are not additive.
- Purchase record share is not revenue share.
- Normalized prices are not INR revenue.

---

## General Reporting Notes

- **Dataset period:** 20 September 2018 to 22 September 2020.
- Purchase frequency is measured using distinct purchase dates.
- The source dataset does not contain a reliable transaction or order identifier.
- Original transaction rows were preserved, including repeated identical combinations.
- The warehouse-generated fact key is a technical identifier, not a source transaction ID.
- Normalized price must not be interpreted as rupee revenue or profit.
- Reporting outputs are descriptive and should not be used to claim causal effects.
- Materialized views store query results and do not automatically update when underlying data changes.
- After loading new warehouse data, refresh materialized views to keep reporting outputs current.
- Refresh the customer purchase summary materialized view before refreshing dependent retention and category preference materialized views.

---

## Reporting Object Summary

| Object | Type | Purpose |
|---|---|---|
| `customer_purchase_summary` | View | Customer-level purchase aggregation |
| `customer_purchase_summary_mv` | Materialized View | Stored customer-level purchase summary |
| `customer_overview` | View | Overall customer KPIs |
| `customer_retention_monthly` | Materialized View | Monthly cohort activity |
| `category_preferences` | Materialized View | Category purchasing comparisons |
| `channel_overview` | Materialized View | Sales channel comparison |

**Schema:** `reporting`

**Upstream schemas:** `warehouse` (with customer, article, date, sales channel dimensions and transaction fact data)