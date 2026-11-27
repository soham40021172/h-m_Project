
SELECT
    CASE
        WHEN purchase_date_count = 1 THEN '01. One date'
        WHEN purchase_date_count BETWEEN 2 AND 5 THEN '02. 2-5 dates'
        WHEN purchase_date_count BETWEEN 6 AND 10 THEN '03. 6-10 dates'
        WHEN purchase_date_count BETWEEN 11 AND 20 THEN '04. 11-20 dates'
        WHEN purchase_date_count BETWEEN 21 AND 50 THEN '05. 21-50 dates'
        ELSE '06. 50+ dates'
    END AS purchase_frequency_group,

    COUNT(*) AS customer_count,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM reporting.customer_purchase_summary

GROUP BY 1
ORDER BY 1;
