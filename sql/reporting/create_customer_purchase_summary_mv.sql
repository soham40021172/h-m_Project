
-- Purpose:
-- Create a materialized customer purchase summary.
-- Stores precomputed customer-level purchase metrics.

CREATE MATERIALIZED VIEW reporting.customer_purchase_summary_mv AS

SELECT *
FROM reporting.customer_purchase_summary;


-- Create a unique index on customer_key.
-- This supports efficient lookups and concurrent refreshes.

CREATE UNIQUE INDEX idx_customer_purchase_summary_mv
ON reporting.customer_purchase_summary_mv (customer_key);


-- Update PostgreSQL statistics.

ANALYZE reporting.customer_purchase_summary_mv;
