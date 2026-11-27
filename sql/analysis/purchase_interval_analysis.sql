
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
)

SELECT
    COUNT(*) AS total_purchase_intervals,

    ROUND(
        AVG(
            dd.date_actual - previous_dd.date_actual
        ),
        2
    ) AS average_days_between_purchases,

    PERCENTILE_CONT(0.5) WITHIN GROUP (
        ORDER BY dd.date_actual - previous_dd.date_actual
    ) AS median_days_between_purchases,

    MIN(
        dd.date_actual - previous_dd.date_actual
    ) AS minimum_days,

    MAX(
        dd.date_actual - previous_dd.date_actual
    ) AS maximum_days

FROM purchase_intervals AS pi

INNER JOIN warehouse.dim_date AS dd
    ON pi.date_key = dd.date_key

INNER JOIN warehouse.dim_date AS previous_dd
    ON pi.previous_date_key = previous_dd.date_key

WHERE pi.previous_date_key IS NOT NULL;
