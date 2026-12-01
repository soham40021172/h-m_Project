
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: refresh_reporting.sql
Schema: reporting

Purpose:
Refresh all reporting materialized views after a successful warehouse load.

Refresh order:
1. Customer purchase summary
2. Monthly customer retention
3. Category preferences
4. Channel overview

Notes:
- customer_overview is an ordinary view and needs no refresh.
- Refresh only after warehouse loading and validation succeed.
- This script does not reload staging or warehouse data.
- Standard refresh may temporarily block readers of the affected
  materialized view.
===============================================================================
*/


-- ============================================================================
-- 1. CUSTOMER PURCHASE SUMMARY
-- ============================================================================
-- Base materialized view used by downstream reporting objects.

REFRESH MATERIALIZED VIEW
reporting.customer_purchase_summary_mv;


-- ============================================================================
-- 2. MONTHLY CUSTOMER RETENTION
-- ============================================================================
-- Depends on customer_purchase_summary_mv and warehouse fact/date tables.

REFRESH MATERIALIZED VIEW
reporting.customer_retention_monthly;


-- ============================================================================
-- 3. CATEGORY PREFERENCES
-- ============================================================================
-- Depends on customer_purchase_summary_mv and warehouse fact/article tables.

REFRESH MATERIALIZED VIEW
reporting.category_preferences;


-- ============================================================================
-- 4. CHANNEL OVERVIEW
-- ============================================================================
-- Depends on warehouse fact and sales channel dimension tables.

REFRESH MATERIALIZED VIEW
reporting.channel_overview;


-- ============================================================================
-- 5. UPDATE QUERY PLANNER STATISTICS
-- ============================================================================

ANALYZE reporting.customer_purchase_summary_mv;

ANALYZE reporting.customer_retention_monthly;

ANALYZE reporting.category_preferences;

ANALYZE reporting.channel_overview;
