
CREATE OR REPLACE VIEW reporting.customer_purchase_summary AS

SELECT
    dc.customer_key,
    dc.customer_id,

    MIN(dd.date_actual) AS first_purchase_date,
    MAX(dd.date_actual) AS last_purchase_date,

    COUNT(*) AS purchase_record_count,

    COUNT(DISTINCT dd.date_actual) AS purchase_date_count,

    SUM(ft.normalized_price) AS total_normalized_price,

    AVG(ft.normalized_price) AS average_normalized_price

FROM warehouse.fact_transactions AS ft

INNER JOIN warehouse.dim_customer AS dc
    ON ft.customer_key = dc.customer_key

INNER JOIN warehouse.dim_date AS dd
    ON ft.date_key = dd.date_key

GROUP BY
    dc.customer_key,
    dc.customer_id;
