
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: investigate_duplicates.sql
Schema: staging

Purpose:
Investigate repeated transaction combinations in the raw transaction dataset.

Important limitation:
The source dataset does not contain a unique transaction identifier.
Identical combinations of the five available columns cannot conclusively
be classified as accidental duplicates or separate purchase events.

Decision:
Preserve all original transaction rows.
No deduplication is performed.
===============================================================================
*/


-- ============================================================================
-- 1. Investigate repeated combinations across four columns (excluding price)
-- ============================================================================
-- This identifies records that share the same date, customer, article,
-- and sales channel, even if their prices differ.

SELECT
    t_dat,
    customer_id,
    article_id,
    sales_channel_id,
    COUNT(*) AS record_count

FROM staging.stg_transactions

GROUP BY
    t_dat,
    customer_id,
    article_id,
    sales_channel_id

HAVING COUNT(*) > 1

ORDER BY record_count DESC

LIMIT 20;


-- ============================================================================
-- 2. Investigate exact repeated combinations across all five columns
-- ============================================================================
-- This identifies repeated combinations including price.
-- The result does NOT prove that these are accidental duplicates.

SELECT
    t_dat,
    customer_id,
    article_id,
    price,
    sales_channel_id,
    COUNT(*) AS record_count

FROM staging.stg_transactions

GROUP BY
    t_dat,
    customer_id,
    article_id,
    price,
    sales_channel_id

HAVING COUNT(*) > 1

ORDER BY record_count DESC

LIMIT 20;


-- ============================================================================
-- 3. Quantify repeated groups
-- ============================================================================
-- Metrics:
-- repeated_group_count:
--   Number of distinct five-column combinations occurring more than once.
--
-- rows_in_repeated_groups:
--   Total source rows belonging to those repeated groups.
--
-- excess_repeated_rows:
--   Number of occurrences beyond one row per repeated group.
--
-- These are descriptive metrics, not confirmed accidental duplicate counts.

SELECT
    COUNT(*) AS repeated_group_count,

    SUM(record_count) AS rows_in_repeated_groups,

    SUM(record_count - 1) AS excess_repeated_rows

FROM (
    SELECT
        COUNT(*) AS record_count

    FROM staging.stg_transactions

    GROUP BY
        t_dat,
        customer_id,
        article_id,
        price,
        sales_channel_id

    HAVING COUNT(*) > 1

) AS repeated_groups;


-- ============================================================================
-- 4. Investigate a specific repeated combination
-- ============================================================================
-- Example combination identified during initial investigation.
-- Change the values if you want to inspect a different combination.

SELECT
    t_dat,
    customer_id,
    article_id,
    price,
    sales_channel_id,
    COUNT(*) AS record_count

FROM staging.stg_transactions

WHERE
    t_dat = DATE '2018-10-14'

    AND customer_id =
        'd00063b94dcb1342869d4994844a2742b5d62927f36843164fb3f818f630bca9'

    AND article_id = '0678342001'

    AND sales_channel_id = 1

GROUP BY
    t_dat,
    customer_id,
    article_id,
    price,
    sales_channel_id;


-- ============================================================================
-- DATA QUALITY DECISION
-- ============================================================================
-- Preserve all 31,788,324 original transaction rows.
--
-- Repeated combinations are not removed because the dataset does not contain
-- a unique source transaction identifier that would allow us to distinguish
-- accidental duplication from legitimate repeated purchase events.
