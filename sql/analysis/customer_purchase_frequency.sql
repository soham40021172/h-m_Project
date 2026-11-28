
SELECT
    CASE
        WHEN purchase_date_count = 1
            THEN 'One-time purchaser'
        ELSE 'Repeat purchaser'
    END AS customer_type,

    COUNT(*) AS customer_count,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM reporting.customer_purchase_summary_mv

GROUP BY
    CASE
        WHEN purchase_date_count = 1
            THEN 'One-time purchaser'
        ELSE 'Repeat purchaser'
    END

ORDER BY customer_count DESC;
