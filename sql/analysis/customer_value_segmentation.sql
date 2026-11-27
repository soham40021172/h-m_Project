WITH customer_metrics AS (
    SELECT
        customer_key,
        purchase_date_count,
        total_normalized_price,
        total_normalized_price / purchase_date_count
            AS value_per_purchase_date
    FROM reporting.customer_purchase_summary
),

segmented_customers AS (
    SELECT
        customer_key,

        CASE
            WHEN purchase_date_count = 1 THEN 'One-time'
            WHEN purchase_date_count BETWEEN 2 AND 5 THEN 'Occasional'
            WHEN purchase_date_count BETWEEN 6 AND 20 THEN 'Regular'
            ELSE 'Frequent'
        END AS frequency_segment,

        CASE
            WHEN value_per_purchase_date <= 0.047406779661016946
                THEN 'Lower'
            WHEN value_per_purchase_date <= 0.07279661016949153
                THEN 'Mid-low'
            WHEN value_per_purchase_date <= 0.11694703389830508
                THEN 'Mid-high'
            ELSE 'Higher'
        END AS value_segment

    FROM customer_metrics
)

SELECT
    frequency_segment,
    value_segment,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM segmented_customers
GROUP BY
    frequency_segment,
    value_segment
ORDER BY
    CASE frequency_segment
        WHEN 'One-time' THEN 1
        WHEN 'Occasional' THEN 2
        WHEN 'Regular' THEN 3
        WHEN 'Frequent' THEN 4
    END,
    CASE value_segment
        WHEN 'Lower' THEN 1
        WHEN 'Mid-low' THEN 2
        WHEN 'Mid-high' THEN 3
        WHEN 'Higher' THEN 4
    END;