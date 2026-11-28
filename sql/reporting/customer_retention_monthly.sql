CREATE MATERIALIZED VIEW reporting.customer_retention_monthly AS

WITH customer_cohorts AS (
    SELECT
        customer_key,
        DATE_TRUNC('month', first_purchase_date)::date
            AS cohort_month
    FROM reporting.customer_purchase_summary_mv
),

monthly_activity AS (
    SELECT DISTINCT
        ft.customer_key,
        DATE_TRUNC('month', dd.date_actual)::date
            AS activity_month
    FROM warehouse.fact_transactions AS ft
    INNER JOIN warehouse.dim_date AS dd
        ON ft.date_key = dd.date_key
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_customers
    FROM customer_cohorts
    GROUP BY cohort_month
),

cohort_activity AS (
    SELECT
        cc.cohort_month,

        (
            (
                EXTRACT(YEAR FROM ma.activity_month)
                - EXTRACT(YEAR FROM cc.cohort_month)
            ) * 12
            +
            (
                EXTRACT(MONTH FROM ma.activity_month)
                - EXTRACT(MONTH FROM cc.cohort_month)
            )
        )::integer AS cohort_index,

        COUNT(*) AS active_customers

    FROM customer_cohorts AS cc
    INNER JOIN monthly_activity AS ma
        ON cc.customer_key = ma.customer_key

    WHERE ma.activity_month >= cc.cohort_month

    GROUP BY
        cc.cohort_month,
        cohort_index
)

SELECT
    ca.cohort_month,
    ca.cohort_index,
    cs.cohort_customers,
    ca.active_customers,

    ROUND(
        ca.active_customers * 100.0
        / cs.cohort_customers,
        2
    ) AS retention_percentage

FROM cohort_activity AS ca
INNER JOIN cohort_sizes AS cs
    ON ca.cohort_month = cs.cohort_month;

CREATE UNIQUE INDEX idx_customer_retention_monthly
ON reporting.customer_retention_monthly (
    cohort_month,
    cohort_index
);

ANALYZE reporting.customer_retention_monthly;
