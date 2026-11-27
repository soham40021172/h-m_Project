
WITH customer_purchase_dates AS (
    SELECT
        customer_key,
        COUNT(DISTINCT date_key) AS purchase_date_count
    FROM warehouse.fact_transactions
    GROUP BY customer_key
),

customer_type AS (
    SELECT
        customer_key,
        CASE
            WHEN purchase_date_count = 1
                THEN 'One-time purchaser'
            ELSE 'Repeat purchaser'
        END AS customer_type
    FROM customer_purchase_dates
),

category_records AS (
    SELECT
        ct.customer_type,
        da.product_group_name,
        COUNT(*) AS purchase_records
    FROM warehouse.fact_transactions ft
    INNER JOIN customer_type ct
        ON ft.customer_key = ct.customer_key
    INNER JOIN warehouse.dim_article da
        ON ft.article_key = da.article_key
    GROUP BY
        ct.customer_type,
        da.product_group_name
),

group_totals AS (
    SELECT
        customer_type,
        SUM(purchase_records) AS total_purchase_records
    FROM category_records
    GROUP BY customer_type
)

SELECT
    cr.customer_type,
    cr.product_group_name,
    cr.purchase_records,
    gt.total_purchase_records,
    ROUND(
        cr.purchase_records * 100.0 /
        gt.total_purchase_records,
        2
    ) AS category_purchase_share
FROM category_records cr
INNER JOIN group_totals gt
    ON cr.customer_type = gt.customer_type
ORDER BY
    cr.customer_type,
    cr.purchase_records DESC;
