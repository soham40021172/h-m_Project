
WITH customer_months AS (
    SELECT DISTINCT
        ft.customer_key,
        DATE_TRUNC('month', dd.date_actual)::DATE
            AS activity_month
    FROM warehouse.fact_transactions AS ft
    INNER JOIN warehouse.dim_date AS dd
        ON ft.date_key = dd.date_key
),

customer_cohorts AS (
    SELECT
        customer_key,
        MIN(activity_month) AS cohort_month
    FROM customer_months
    GROUP BY customer_key
),

cohort_activity AS (
    SELECT
        cm.customer_key,
        cc.cohort_month,
        cm.activity_month,

        (
            EXTRACT(YEAR FROM cm.activity_month) -
            EXTRACT(YEAR FROM cc.cohort_month)
        ) * 12
        +
        (
            EXTRACT(MONTH FROM cm.activity_month) -
            EXTRACT(MONTH FROM cc.cohort_month)
        ) AS cohort_index

    FROM customer_months AS cm
    INNER JOIN customer_cohorts AS cc
        ON cm.customer_key = cc.customer_key
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_month
)

SELECT
    ca.cohort_month,
    ca.cohort_index,
    COUNT(DISTINCT ca.customer_key) AS active_customers,
    cs.cohort_size,

    ROUND(
        COUNT(DISTINCT ca.customer_key) * 100.0 /
        cs.cohort_size,
        2
    ) AS retention_percentage

FROM cohort_activity AS ca

INNER JOIN cohort_sizes AS cs
    ON ca.cohort_month = cs.cohort_month

GROUP BY
    ca.cohort_month,
    ca.cohort_index,
    cs.cohort_size

ORDER BY
    ca.cohort_month,
    ca.cohort_index;
