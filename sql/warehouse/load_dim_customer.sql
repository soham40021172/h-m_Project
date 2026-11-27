
-- =====================================================
-- Load Customer Dimension
-- Source: staging.stg_customers
-- Target: warehouse.dim_customer
-- =====================================================

INSERT INTO warehouse.dim_customer (
    customer_id,
    fn,
    active,
    club_member_status,
    fashion_news_frequency,
    age,
    postal_code
)
SELECT
    customer_id,
    fn,
    active,

    NULLIF(BTRIM(club_member_status), '') AS club_member_status,

    CASE
        WHEN NULLIF(BTRIM(fashion_news_frequency), '') IS NULL
            THEN NULL
        WHEN UPPER(BTRIM(fashion_news_frequency)) = 'NONE'
            THEN 'NONE'
        ELSE BTRIM(fashion_news_frequency)
    END AS fashion_news_frequency,

    age,
    postal_code

FROM staging.stg_customers;
