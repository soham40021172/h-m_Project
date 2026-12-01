
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: validate_customers.sql
Schema: staging

Purpose:
Validate the quality and completeness of customer staging data.

Checks:
1. Total customer records
2. Missing values, including empty text values
3. Duplicate customer identifiers
4. Age range validity
5. Customer membership status distribution
6. Fashion news frequency distribution
7. FN and Active indicator distributions
8. Customer age distribution

Data quality decisions:
- customer_id is the candidate primary key.
- Missing FN and Active values are not assumed to mean FALSE.
- Missing age values are not imputed.
- Original staging records are preserved.
===============================================================================
*/


-- ============================================================================
-- 1. Overall customer data quality
-- ============================================================================

SELECT
    COUNT(*) AS total_rows,

    COUNT(DISTINCT customer_id) AS distinct_customer_ids,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(customer_id), '') IS NULL
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE fn IS NULL
    ) AS missing_fn,

    COUNT(*) FILTER (
        WHERE active IS NULL
    ) AS missing_active,

    COUNT(*) FILTER (
        WHERE club_member_status IS NULL
           OR BTRIM(club_member_status) = ''
    ) AS missing_club_member_status,

    COUNT(*) FILTER (
        WHERE fashion_news_frequency IS NULL
           OR BTRIM(fashion_news_frequency) = ''
    ) AS missing_fashion_news_frequency,

    COUNT(*) FILTER (
        WHERE age IS NULL
    ) AS missing_age,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(postal_code), '') IS NULL
    ) AS missing_postal_code,

    COUNT(*) FILTER (
        WHERE age < 16 OR age > 99
    ) AS age_out_of_observed_range

FROM staging.stg_customers;


-- ============================================================================
-- 2. Check duplicate customer identifiers
-- ============================================================================

SELECT
    customer_id,
    COUNT(*) AS record_count

FROM staging.stg_customers

GROUP BY customer_id

HAVING COUNT(*) > 1

ORDER BY record_count DESC

LIMIT 20;


-- ============================================================================
-- 3. Customer membership status distribution
-- ============================================================================

SELECT
    NULLIF(BTRIM(club_member_status), '') AS club_member_status,

    COUNT(*) AS customer_count,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_customers

FROM staging.stg_customers

GROUP BY NULLIF(BTRIM(club_member_status), '')

ORDER BY customer_count DESC;


-- ============================================================================
-- 4. Fashion news frequency distribution
-- ============================================================================

SELECT
    NULLIF(BTRIM(fashion_news_frequency), '') AS fashion_news_frequency,

    COUNT(*) AS customer_count,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_customers

FROM staging.stg_customers

GROUP BY NULLIF(BTRIM(fashion_news_frequency), '')

ORDER BY customer_count DESC;


-- ============================================================================
-- 5. FN and Active indicator distributions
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
-- 6. Inspect non-standard fashion news frequency values
-- ============================================================================

SELECT
    fashion_news_frequency,
    COUNT(*) AS customer_count

FROM staging.stg_customers

WHERE fashion_news_frequency IS NOT NULL
  AND BTRIM(fashion_news_frequency) <> ''
  AND UPPER(BTRIM(fashion_news_frequency)) NOT IN (
      'NONE',
      'REGULARLY',
      'MONTHLY'
  )

GROUP BY fashion_news_frequency

ORDER BY customer_count DESC;


-- ============================================================================
-- 7. Customer age distribution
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
    ) AS age_out_of_observed_range

FROM staging.stg_customers;


-- ============================================================================
-- DATA QUALITY DECISION
-- ============================================================================
-- customer_id is the candidate primary key for the customer dimension.
--
-- Missing FN and Active values are preserved; they are not interpreted as
-- FALSE or zero.
--
-- Missing ages are preserved as NULL. Mean age is not used for imputation.
--
-- Empty membership and fashion-news values are inspected separately.
--
-- Original staging records are not deleted.
