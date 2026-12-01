
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: validate_articles.sql
Schema: staging

Purpose:
Validate article data completeness, uniqueness and category information.

Checks:
1. Total article records
2. Unique article identifiers
3. Missing values, including empty text values
4. Duplicate article identifiers
5. Product code distribution
6. Product group distribution

Data quality decisions:
- article_id is the candidate primary key.
- product_code can be shared by multiple article IDs.
- Missing descriptions are preserved as NULL during warehouse loading.
- Original staging records are not deleted.
===============================================================================
*/


-- ============================================================================
-- 1. Overall article data quality
-- ============================================================================

SELECT
    COUNT(*) AS total_rows,

    COUNT(DISTINCT article_id) AS distinct_article_ids,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(article_id), '') IS NULL
    ) AS missing_article_ids,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(product_code), '') IS NULL
    ) AS missing_product_codes,

    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(prod_name), '') IS NULL
    ) AS missing_product_names,

    COUNT(*) FILTER (
        WHERE product_type_name IS NULL
           OR BTRIM(product_type_name) = ''
    ) AS missing_product_type,

    COUNT(*) FILTER (
        WHERE product_group_name IS NULL
           OR BTRIM(product_group_name) = ''
    ) AS missing_product_group,

    COUNT(*) FILTER (
        WHERE colour_group_name IS NULL
           OR BTRIM(colour_group_name) = ''
    ) AS missing_colour_group,

    COUNT(*) FILTER (
        WHERE department_name IS NULL
           OR BTRIM(department_name) = ''
    ) AS missing_department,

    COUNT(*) FILTER (
        WHERE index_name IS NULL
           OR BTRIM(index_name) = ''
    ) AS missing_index,

    COUNT(*) FILTER (
        WHERE section_name IS NULL
           OR BTRIM(section_name) = ''
    ) AS missing_section,

    COUNT(*) FILTER (
        WHERE garment_group_name IS NULL
           OR BTRIM(garment_group_name) = ''
    ) AS missing_garment_group,

    COUNT(*) FILTER (
        WHERE detail_desc IS NULL
           OR BTRIM(detail_desc) = ''
    ) AS missing_detail_description

FROM staging.stg_articles;


-- ============================================================================
-- 2. Check duplicate article identifiers
-- ============================================================================

SELECT
    article_id,
    COUNT(*) AS record_count

FROM staging.stg_articles

GROUP BY article_id

HAVING COUNT(*) > 1

ORDER BY record_count DESC

LIMIT 20;


-- ============================================================================
-- 3. Check product code distribution
-- ============================================================================
-- product_code can be shared by multiple article IDs.
-- It must not be treated as the article primary key.

SELECT
    COUNT(*) AS total_article_rows,

    COUNT(DISTINCT product_code) AS distinct_product_codes,

    COUNT(*) - COUNT(DISTINCT product_code)
        AS additional_rows_sharing_product_codes

FROM staging.stg_articles;


-- ============================================================================
-- 4. Missing values across all 25 columns
-- ============================================================================

SELECT
    COUNT(*) FILTER (WHERE NULLIF(BTRIM(article_id), '') IS NULL)
        AS article_id_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(product_code), '') IS NULL)
        AS product_code_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(prod_name), '') IS NULL)
        AS prod_name_missing,

    COUNT(*) FILTER (WHERE product_type_no IS NULL)
        AS product_type_no_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(product_type_name), '') IS NULL)
        AS product_type_name_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(product_group_name), '') IS NULL)
        AS product_group_name_missing,

    COUNT(*) FILTER (WHERE graphical_appearance_no IS NULL)
        AS graphical_appearance_no_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(graphical_appearance_name), '') IS NULL)
        AS graphical_appearance_name_missing,

    COUNT(*) FILTER (WHERE colour_group_code IS NULL)
        AS colour_group_code_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(colour_group_name), '') IS NULL)
        AS colour_group_name_missing,

    COUNT(*) FILTER (WHERE perceived_colour_value_id IS NULL)
        AS perceived_colour_value_id_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(perceived_colour_value_name), '') IS NULL)
        AS perceived_colour_value_name_missing,

    COUNT(*) FILTER (WHERE perceived_colour_master_id IS NULL)
        AS perceived_colour_master_id_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(perceived_colour_master_name), '') IS NULL)
        AS perceived_colour_master_name_missing,

    COUNT(*) FILTER (WHERE department_no IS NULL)
        AS department_no_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(department_name), '') IS NULL)
        AS department_name_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(index_code), '') IS NULL)
        AS index_code_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(index_name), '') IS NULL)
        AS index_name_missing,

    COUNT(*) FILTER (WHERE index_group_no IS NULL)
        AS index_group_no_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(index_group_name), '') IS NULL)
        AS index_group_name_missing,

    COUNT(*) FILTER (WHERE section_no IS NULL)
        AS section_no_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(section_name), '') IS NULL)
        AS section_name_missing,

    COUNT(*) FILTER (WHERE garment_group_no IS NULL)
        AS garment_group_no_missing,

    COUNT(*) FILTER (WHERE NULLIF(BTRIM(garment_group_name), '') IS NULL)
        AS garment_group_name_missing,

    COUNT(*) FILTER (WHERE detail_desc IS NULL OR BTRIM(detail_desc) = '')
        AS detail_desc_missing

FROM staging.stg_articles;


-- ============================================================================
-- 5. Product group distribution
-- ============================================================================

SELECT
    product_group_name,
    COUNT(*) AS article_count

FROM staging.stg_articles

GROUP BY product_group_name

ORDER BY article_count DESC;


-- ============================================================================
-- DATA QUALITY DECISION
-- ============================================================================
-- article_id is the candidate primary key for the article dimension.
--
-- product_code is not unique and must not be used as the article primary key.
--
-- Missing detail descriptions are preserved as NULL unless a specific
-- business requirement justifies another treatment.
--
-- Original staging records