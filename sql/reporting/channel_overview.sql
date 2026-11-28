CREATE MATERIALIZED VIEW reporting.channel_overview AS

SELECT
    dsc.channel_key,
    dsc.sales_channel_id,
    dsc.channel_name,

    COUNT(*) AS purchase_record_count,

    COUNT(DISTINCT ft.customer_key) AS unique_customers,

    ROUND(
        AVG(ft.normalized_price),
        6
    ) AS avg_normalized_price_per_record,

    ROUND(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER (),
        2
    ) AS purchase_record_share_percentage

FROM warehouse.fact_transactions AS ft

INNER JOIN warehouse.dim_sales_channel AS dsc
    ON ft.channel_key = dsc.channel_key

GROUP BY
    dsc.channel_key,
    dsc.sales_channel_id,
    dsc.channel_name;


CREATE UNIQUE INDEX idx_channel_overview
ON reporting.channel_overview (channel_key);

ANALYZE reporting.channel_overview;
