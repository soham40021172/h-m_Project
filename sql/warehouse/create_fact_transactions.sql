
-- ============================================================
-- H&M Customer Retention & Purchase Intelligence
-- Warehouse: Fact Table Creation
-- Grain: One row per source staging transaction record
-- ============================================================

CREATE TABLE warehouse.fact_transactions (

    -- Warehouse-generated technical identifier.
    -- This is NOT a source transaction ID.
    fact_transaction_key BIGINT
        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Foreign keys to dimension tables
    customer_key BIGINT NOT NULL,
    article_key BIGINT NOT NULL,
    date_key INTEGER NOT NULL,
    channel_key SMALLINT NOT NULL,

    -- Original normalized price; not INR revenue
    normalized_price NUMERIC NOT NULL,

    -- Referential integrity
    CONSTRAINT fk_fact_customer
        FOREIGN KEY (customer_key)
        REFERENCES warehouse.dim_customer(customer_key),

    CONSTRAINT fk_fact_article
        FOREIGN KEY (article_key)
        REFERENCES warehouse.dim_article(article_key),

    CONSTRAINT fk_fact_date
        FOREIGN KEY (date_key)
        REFERENCES warehouse.dim_date(date_key),

    CONSTRAINT fk_fact_channel
        FOREIGN KEY (channel_key)
        REFERENCES warehouse.dim_sales_channel(channel_key)
);
