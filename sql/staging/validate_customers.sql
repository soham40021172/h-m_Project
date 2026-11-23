
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: validate_customers.sql
Schema: staging

Purpose:
Validate the quality and completeness of customer staging data.

Checks:
1. Total customer records
2. Missing values
3. Duplicate customer identifiers
4. Age validity
5. Customer status validity
===============================================================================
*/


-- ============================================================================
-- 1. Overall customer data quality
-- ============================================================================

SELECT

    COUNT(*) AS total_rows,

    COUNT(DISTINCT customer_id) AS distinct_customer_ids,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE FN IS NULL
    ) AS missing_fn,

    COUNT(*) FILTER (
        WHERE Active IS NULL
    ) AS missing_active,

    COUNT(*) FILTER (
        WHERE club_member_status IS NULL
    ) AS missing_club_member_status,

    COUNT(*) FILTER (
        WHERE fashion_news_frequency IS NULL
    ) AS missing_fashion_news_frequency,

    COUNT(*) FILTER (
        WHERE age IS NULL
    ) AS missing_age,

    COUNT(*) FILTER (
        WHERE postal_code IS NULL
    ) AS missing_postal_code,

    COUNT(*) FILTER (
        WHERE age < 16 OR age > 99
    ) AS invalid_age_records

FROM staging.stg_customers;

-- ============================================================================
-- 2. Customer membership status distribution
-- ============================================================================

SELECT

    club_member_status,

    COUNT(*) AS customer_count,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_customers

FROM staging.stg_customers

GROUP BY club_member_status

ORDER BY customer_count DESC;

-- ============================================================================
-- 3. Fashion news frequency distribution
-- ============================================================================

SELECT

    fashion_news_frequency,

    COUNT(*) AS customer_count,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_customers

FROM staging.stg_customers

GROUP BY fashion_news_frequency

ORDER BY customer_count DESC;

-- ============================================================================
-- 4. FN and Active indicator distributions
-- ============================================================================

SELECT

    fn,

    COUNT(*) AS customer_count

FROM staging.stg_customers

GROUP BY fn

ORDER BY fn;


SELECT

    active,

    COUNT(*) AS customer_count

FROM staging.stg_customers

GROUP BY active

ORDER BY active;

-- ============================================================================
-- 5. Customer age distribution
-- ============================================================================

SELECT

    MIN(age) AS minimum_age,

    MAX(age) AS maximum_age,

    ROUND(AVG(age)::NUMERIC, 2) AS average_age,

    PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY age) AS median_age,

    PERCENTILE_CONT(0.25)
        WITHIN GROUP (ORDER BY age) AS first_quartile,

    PERCENTILE_CONT(0.75)
        WITHIN GROUP (ORDER BY age) AS third_quartile,

    COUNT(*) FILTER (
        WHERE age IS NULL
    ) AS missing_age,

    COUNT(*) FILTER (
        WHERE age < 16 OR age > 99
    ) AS invalid_age

FROM staging.stg_customers;