
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: validate_transactions.sql
Schema: staging

Purpose:
Validate the quality and completeness of the staging transaction table.

Checks:
1. Total row count
2. Transaction date range
3. Missing values
4. Invalid prices
5. Invalid sales channel values
6. Sales channel distribution
7. Price distribution
8. Transaction distribution by year and month
9. Customer and article referential integrity

Data quality decisions:
- Preserve every original transaction record.
- Do not delete repeated combinations without evidence of accidental duplication.
- The source contains no unique transaction identifier.
- Price is normalized and must not be presented as INR revenue.
- Sales channel values are expected to be 1 and 2.
===============================================================================
*/


-- ============================================================================
-- 1. Overall transaction data quality
-- ============================================================================

SELECT
    COUNT(*) AS total_rows,

    MIN(t_dat) AS earliest_transaction_date,

    MAX(t_dat) AS latest_transaction_date,

    COUNT(*) FILTER (
        WHERE t_dat IS NULL
    ) AS missing_dates,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(customer_id), '') IS NULL
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(article_id), '') IS NULL
    ) AS missing_article_ids,

    COUNT(*) FILTER (
        WHERE price IS NULL OR price <= 0
    ) AS invalid_prices,

    COUNT(*) FILTER (
        WHERE sales_channel_id IS NULL
           OR sales_channel_id NOT IN (1, 2)
    ) AS invalid_channels

FROM staging.stg_transactions;


-- ============================================================================
-- 2. Validate sales channel distribution
-- ============================================================================
-- Counts transaction records by sales channel.
-- This is record count, NOT unique customer count or revenue share.

SELECT
    sales_channel_id,

    COUNT(*) AS transaction_record_count,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_records

FROM staging.stg_transactions

GROUP BY sales_channel_id

ORDER BY sales_channel_id;


-- ============================================================================
-- 3. Validate transaction price distribution
-- ============================================================================
-- Price is normalized in the source dataset.
-- It must NOT be interpreted directly as INR revenue.

SELECT
    MIN(price) AS minimum_price,

    MAX(price) AS maximum_price,

    ROUND(AVG(price)::NUMERIC, 8) AS average_price,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY price)::NUMERIC,
        8
    ) AS median_price,

    COUNT(*) FILTER (
        WHERE price IS NULL OR price <= 0
    ) AS invalid_prices,

    COUNT(*) FILTER (
        WHERE price > 1
    ) AS prices_above_1

FROM staging.stg_transactions;


-- ============================================================================
-- 4. Validate transaction records by year
-- ============================================================================

SELECT
    EXTRACT(YEAR FROM t_dat)::INTEGER AS transaction_year,

    COUNT(*) AS transaction_record_count,

    MIN(t_dat) AS first_transaction_date,

    MAX(t_dat) AS last_transaction_date

FROM staging.stg_transactions

GROUP BY EXTRACT(YEAR FROM t_dat)

ORDER BY transaction_year;


-- ============================================================================
-- 5. Validate transaction records by month
-- ============================================================================

SELECT
    DATE_TRUNC('month', t_dat)::DATE AS transaction_month,

    COUNT(*) AS transaction_record_count

FROM staging.stg_transactions

GROUP BY DATE_TRUNC('month', t_dat)

ORDER BY transaction_month;


-- ============================================================================
-- 6. Validate customer and article references
-- ============================================================================
-- Identifies transaction records referencing unknown customers or articles.
-- This can be resource-intensive on the full transaction table.

SELECT
    COUNT(*) FILTER (
        WHERE c.customer_id IS NULL
    ) AS transactions_with_unknown_customers,

    COUNT(*) FILTER (
        WHERE a.article_id IS NULL
    ) AS transactions_with_unknown_articles

FROM staging.stg_transactions AS t

LEFT JOIN staging.stg_customers AS c
    ON t.customer_id = c.customer_id

LEFT JOIN staging.stg_articles AS a
    ON t.article_id = a.article_id

WHERE c.customer_id IS NULL
   OR a.article_id IS NULL;


-- ============================================================================
-- DATA QUALITY DECISION
-- ============================================================================
-- Preserve all original transaction records.
--
-- Do not delete repeated combinations. Repeated combinations are not
-- automatically proof of accidental duplication.
--
-- The source has no unique transaction identifier. The warehouse-generated
-- fact key is a technical key, not a source transaction ID.
--
-- The price column is normalized and must not be presented as INR revenue.
--
-- Sales channel values are expected to be 1 and 2.
--
-- Referential integrity must be checked before loading the fact table.
