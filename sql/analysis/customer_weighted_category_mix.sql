
WITH customer_type AS (
    SELECT
        customer_key,
        CASE
            WHEN purchase_date_count = 1
                THEN 'One-time purchaser'
            ELSE 'Repeat purchaser'
        END AS customer_type
    FROM reporting.customer_purchase_summary
),

customer_category_counts AS (
    SELECT
        ft.customer_key,
        da.product_group_name,
        COUNT(*) AS category_records
    FROM warehouse.fact_transactions ft
    INNER JOIN warehouse.dim_article da
        ON ft.article_key = da.article_key
    GROUP BY
        ft.customer_key,
        da.product_group_name
),

customer_totals AS (
    SELECT
        customer_key,
        SUM(category_records) AS total_records
    FROM customer_category_counts
    GROUP BY customer_key
),

customer_category_shares AS (
    SELECT
        ccc.customer_key,
        ccc.product_group_name,
        ccc.category_records * 100.0 /
            ct.total_records AS category_share
    FROM customer_category_counts ccc
    INNER JOIN customer_totals ct
        ON ccc.customer_key = ct.customer_key
),

group_category_mix AS (
    SELECT
        ct.customer_type,
        ccs.product_group_name,
        AVG(ccs.category_share) AS average_customer_share,
        COUNT(*) AS customers_in_category
    FROM customer_category_shares ccs
    INNER JOIN customer_type ct
        ON ccs.customer_key = ct.customer_key
    GROUP BY
        ct.customer_type,
        ccs.product_group_name
)

SELECT
    customer_type,
    product_group_name,
    ROUND(average_customer_share::NUMERIC, 2)
        AS average_customer_category_share,
    customers_in_category
FROM group_category_mix
ORDER BY
    customer_type,
    average_customer_share DESC;
