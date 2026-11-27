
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

customer_categories AS (
    SELECT DISTINCT
        ft.customer_key,
        da.product_group_name
    FROM warehouse.fact_transactions ft
    INNER JOIN warehouse.dim_article da
        ON ft.article_key = da.article_key
),

category_customers AS (
    SELECT
        ct.customer_type,
        cc.product_group_name,
        COUNT(DISTINCT cc.customer_key) AS customers_buying_category
    FROM customer_categories cc
    INNER JOIN customer_type ct
        ON cc.customer_key = ct.customer_key
    GROUP BY
        ct.customer_type,
        cc.product_group_name
),

group_sizes AS (
    SELECT
        customer_type,
        COUNT(*) AS total_customers
    FROM customer_type
    GROUP BY customer_type
)

SELECT
    c.customer_type,
    c.product_group_name,
    c.customers_buying_category,
    g.total_customers,
    ROUND(
        c.customers_buying_category * 100.0 /
        g.total_customers,
        2
    ) AS customer_penetration_percentage
FROM category_customers c
INNER JOIN group_sizes g
    ON c.customer_type = g.customer_type
ORDER BY
    c.customer_type,
    customer_penetration_percentage DESC;
