
-- =====================================================
-- Load Sales Channel Dimension
-- Source: Known sales_channel_id values
-- =====================================================

INSERT INTO warehouse.dim_sales_channel (
    channel_key,
    sales_channel_id,
    channel_name
)
VALUES
    (1, 1, 'Channel 1'),
    (2, 2, 'Channel 2');
