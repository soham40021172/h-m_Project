
-- ============================================================
-- Load Fact Transactions
-- Source: staging.stg_transactions
-- Target: warehouse.fact_transactions
--
-- Grain: One row per original source transaction record.
-- No deduplication or aggregation.
-- ============================================================

INSERT INTO warehouse.fact_transactions (
    customer_key,
    article_key,
    date_key,
    channel_key,
    normalized_price
)
SELECT
    dc.customer_key,
    da.article_key,
    dd.date_key,
    dsc.channel_key,
    st.price AS normalized_price

FROM staging.stg_transactions AS st

INNER JOIN warehouse.dim_customer AS dc
    ON st.customer_id = dc.customer_id

INNER JOIN warehouse.dim_article AS da
    ON st.article_id = da.article_id

INNER JOIN warehouse.dim_date AS dd
    ON st.t_dat = dd.date_actual

INNER JOIN warehouse.dim_sales_channel AS dsc
    ON st.sales_channel_id = dsc.sales_channel_id;
