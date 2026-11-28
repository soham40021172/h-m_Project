CREATE MATERIALIZED VIEW reporting.category_preferences AS

WITH customer_segments AS (
    SELECT
        customer_key,
        purchase_record_count,

        CASE
            WHEN purchase_date_count = 1
                THEN 'One-time'
            ELSE 'Repeat'
        END AS customer_type

    FROM reporting.customer_purchase_summary_mv
),

group_sizes AS (
    SELECT
        customer_type,
        COUNT(*) AS group_customers
    FROM customer_segments
    GROUP BY customer_type
),

customer_category_records AS (
    SELECT
        cs.customer_key,
        cs.customer_type,
        cs.purchase_record_count,
        da.product_group_name,
        COUNT(*) AS category_records

    FROM customer_segments AS cs

    INNER JOIN warehouse.fact_transactions AS ft
        ON cs.customer_key = ft.customer_key

    INNER JOIN warehouse.dim_article AS da
        ON ft.article_key = da.article_key

    GROUP BY
        cs.customer_key,
        cs.customer_type,
        cs.purchase_record_count,
        da.product_group_name
)

SELECT
    ccr.customer_type,
    ccr.product_group_name,

    gs.group_customers,

    COUNT(*) AS category_customers,

    ROUND(
        COUNT(*) * 100.0 / gs.group_customers,
        2
    ) AS category_penetration_percentage,

    ROUND(
        SUM(
            ccr.category_records::numeric
            / ccr.purchase_record_count
        ) * 100.0 / gs.group_customers,
        2
    ) AS customer_weighted_category_mix_percentage

FROM customer_category_records AS ccr

INNER JOIN group_sizes AS gs
    ON ccr.customer_type = gs.customer_type

GROUP BY
    ccr.customer_type,
    ccr.product_group_name,
    gs.group_customers;

CREATE UNIQUE INDEX idx_category_preferences
ON reporting.category_preferences (
    customer_type,
    product_group_name
);

ANALYZE reporting.category_preferences;