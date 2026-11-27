
WITH customer_months AS (
    SELECT DISTINCT
        customer_key,
        DATE_TRUNC('month', dd.date_actual)::DATE AS activity_month
    FROM warehouse.fact_transactions ft
    INNER JOIN warehouse.dim_date dd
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
        (
            EXTRACT(YEAR FROM cm.activity_month) -
            EXTRACT(YEAR FROM cc.cohort_month)
        ) * 12
        +
        EXTRACT(MONTH FROM cm.activity_month) -
        EXTRACT(MONTH FROM cc.cohort_month) AS cohort_index
    FROM customer_months cm
    INNER JOIN customer_cohorts cc
        ON cm.customer_key = cc.customer_key
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_month
),

cohort_retention AS (
    SELECT
        ca.cohort_month,
        ca.cohort_index,
        COUNT(DISTINCT ca.customer_key) AS active_customers,
        cs.cohort_size,
        ROUND(
            COUNT(DISTINCT ca.customer_key) * 100.0
            / cs.cohort_size,
            2
        ) AS retention_percentage
    FROM cohort_activity ca
    INNER JOIN cohort_sizes cs
        ON ca.cohort_month = cs.cohort_month
    GROUP BY
        ca.cohort_month,
        ca.cohort_index,
        cs.cohort_size
)

SELECT
    cohort_month,
    MAX(cohort_size) AS cohort_size,

    MAX(retention_percentage) FILTER (WHERE cohort_index = 0) AS month_0,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 1) AS month_1,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 2) AS month_2,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 3) AS month_3,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 4) AS month_4,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 5) AS month_5,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 6) AS month_6,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 7) AS month_7,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 8) AS month_8,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 9) AS month_9,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 10) AS month_10,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 11) AS month_11,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 12) AS month_12,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 13) AS month_13,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 14) AS month_14,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 15) AS month_15,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 16) AS month_16,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 17) AS month_17,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 18) AS month_18,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 19) AS month_19,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 20) AS month_20,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 21) AS month_21,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 22) AS month_22,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 23) AS month_23,
    MAX(retention_percentage) FILTER (WHERE cohort_index = 24) AS month_24

FROM cohort_retention
GROUP BY cohort_month
ORDER BY cohort_month;
