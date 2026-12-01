
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: validate_warehouse.sql
Schema: warehouse

Purpose:
Validate the dimensional warehouse after dimension and fact loading.

Validation areas:
1. Dimension table row counts and business-key uniqueness
2. Dimension missing identifiers
3. Fact table completeness
4. Fact foreign-key integrity
5. Date dimension coverage
6. Source-to-fact reconciliation

Expected production counts:
- dim_customer:       1,371,980
- dim_article:          105,542
- dim_date:                 734
- dim_sales_channel:          2
- fact_transactions: 31,788,324

Important:
- This script performs SELECT queries only.
- It does not modify warehouse data.
- Large fact-table scans may take time.
===============================================================================
*/


-- ============================================================================
-- 1. DIMENSION TABLE ROW COUNTS
-- ============================================================================

SELECT 'dim_customer' AS table_name, COUNT(*) AS total_rows
FROM warehouse.dim_customer

UNION ALL

SELECT 'dim_article', COUNT(*)
FROM warehouse.dim_article

UNION ALL

SELECT 'dim_date', COUNT(*)
FROM warehouse.dim_date

UNION ALL

SELECT 'dim_sales_channel', COUNT(*)
FROM warehouse.dim_sales_channel

ORDER BY table_name;


-- ============================================================================
-- 2. DIMENSION BUSINESS-KEY VALIDATION
-- ============================================================================

SELECT
    'dim_customer' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_business_keys,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL OR BTRIM(customer_id) = ''
    ) AS missing_business_keys
FROM warehouse.dim_customer

UNION ALL

SELECT
    'dim_article',
    COUNT(*),
    COUNT(DISTINCT article_id),
    COUNT(*) FILTER (
        WHERE article_id IS NULL OR BTRIM(article_id) = ''
    )
FROM warehouse.dim_article

UNION ALL

SELECT
    'dim_date',
    COUNT(*),
    COUNT(DISTINCT date_actual),
    COUNT(*) FILTER (
        WHERE date_actual IS NULL
    )
FROM warehouse.dim_date

UNION ALL

SELECT
    'dim_sales_channel',
    COUNT(*),
    COUNT(DISTINCT sales_channel_id),
    COUNT(*) FILTER (
        WHERE sales_channel_id IS NULL
    )
FROM warehouse.dim_sales_channel

ORDER BY table_name;


-- ============================================================================
-- 3. FACT TABLE COMPLETENESS
-- ============================================================================

SELECT
    COUNT(*) AS total_fact_rows,

    COUNT(*) FILTER (
        WHERE customer_key IS NULL
    ) AS missing_customer_keys,

    COUNT(*) FILTER (
        WHERE article_key IS NULL
    ) AS missing_article_keys,

    COUNT(*) FILTER (
        WHERE date_key IS NULL
    ) AS missing_date_keys,

    COUNT(*) FILTER (
        WHERE channel_key IS NULL
    ) AS missing_channel_keys,

    COUNT(*) FILTER (
        WHERE normalized_price IS NULL
    ) AS missing_normalized_prices

FROM warehouse.fact_transactions;


-- ============================================================================
-- 4. FACT FOREIGN-KEY INTEGRITY
-- ============================================================================

SELECT
    COUNT(*) FILTER (
        WHERE dc.customer_key IS NULL
    ) AS invalid_customer_references,

    COUNT(*) FILTER (
        WHERE da.article_key IS NULL
    ) AS invalid_article_references,

    COUNT(*) FILTER (
        WHERE dd.date_key IS NULL
    ) AS invalid_date_references,

    COUNT(*) FILTER (
        WHERE dsc.channel_key IS NULL
    ) AS invalid_channel_references

FROM warehouse.fact_transactions AS ft

LEFT JOIN warehouse.dim_customer AS dc
    ON ft.customer_key = dc.customer_key

LEFT JOIN warehouse.dim_article AS da
    ON ft.article_key = da.article_key

LEFT JOIN warehouse.dim_date AS dd
    ON ft.date_key = dd.date_key

LEFT JOIN warehouse.dim_sales_channel AS dsc
    ON ft.channel_key = dsc.channel_key;


-- ============================================================================
-- 5. DATE DIMENSION COVERAGE
-- ============================================================================

SELECT
    COUNT(*) AS total_dates,
    MIN(date_actual) AS first_date,
    MAX(date_actual) AS last_date,
    COUNT(DISTINCT date_key) AS unique_date_keys,

    COUNT(*) FILTER (
        WHERE date_key <> TO_CHAR(date_actual, 'YYYYMMDD')::INTEGER
    ) AS invalid_date_keys

FROM warehouse.dim_date;


-- ============================================================================
-- 6. FACT TABLE DATE COVERAGE
-- ============================================================================

SELECT
    MIN(dd.date_actual) AS first_transaction_date,
    MAX(dd.date_actual) AS last_transaction_date,
    COUNT(DISTINCT ft.date_key) AS dates_with_transactions

FROM warehouse.fact_transactions AS ft

INNER JOIN warehouse.dim_date AS dd
    ON ft.date_key = dd.date_key;


-- ============================================================================
-- 7. SOURCE-TO-FACT RECONCILIATION
-- ============================================================================

SELECT
    'staging' AS table_name,
    COUNT(*) AS total_rows,
    SUM(price) AS total_normalized_price,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price

FROM staging.stg_transactions

UNION ALL

SELECT
    'warehouse' AS table_name,
    COUNT(*) AS total_rows,
    SUM(normalized_price) AS total_normalized_price,
    MIN(normalized_price) AS minimum_price,
    MAX(normalized_price) AS maximum_price

FROM warehouse.fact_transactions;
