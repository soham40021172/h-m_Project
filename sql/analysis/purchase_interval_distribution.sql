
WITH customer_purchase_dates AS (
    SELECT DISTINCT
        customer_key,
        date_key
    FROM warehouse.fact_transactions
),

purchase_intervals AS (
    SELECT
        customer_key,
        date_key,

        LAG(date_key) OVER (
            PARTITION BY customer_key
            ORDER BY date_key
        ) AS previous_date_key

    FROM customer_purchase_dates
),

interval_days AS (
    SELECT
        dd.date_actual - previous_dd.date_actual
            AS days_between_purchases

    FROM purchase_intervals AS pi

    INNER JOIN warehouse.dim_date AS dd
        ON pi.date_key = dd.date_key

    INNER JOIN warehouse.dim_date AS previous_dd
        ON pi.previous_date_key = previous_dd.date_key

    WHERE pi.previous_date_key IS NOT NULL
)

SELECT
    CASE
        WHEN days_between_purchases <= 7
            THEN '01. 0-7 days'
        WHEN days_between_purchases <= 30
            THEN '02. 8-30 days'
        WHEN days_between_purchases <= 60
            THEN '03. 31-60 days'
        WHEN days_between_purchases <= 90
            THEN '04. 61-90 days'
        WHEN days_between_purchases <= 180
            THEN '05. 91-180 days'
        ELSE '06. 180+ days'
    END AS interval_group,

    COUNT(*) AS interval_count,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS interval_percentage

FROM interval_days

GROUP BY 1
ORDER BY 1;
