
CREATE OR REPLACE VIEW reporting.customer_overview AS

SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE purchase_date_count = 1
    ) AS one_time_customers,

    COUNT(*) FILTER (
        WHERE purchase_date_count > 1
    ) AS repeat_customers,

    ROUND(
        COUNT(*) FILTER (
            WHERE purchase_date_count > 1
        ) * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_percentage,

    ROUND(
        AVG(purchase_date_count),
        2
    ) AS avg_purchase_dates_per_customer,

    ROUND(
        AVG(total_normalized_price),
        4
    ) AS avg_normalized_value_per_customer,

    ROUND(
        AVG(
            total_normalized_price / purchase_date_count
        ),
        4
    ) AS avg_normalized_value_per_purchase_date

FROM reporting.customer_purchase_summary_mv;
