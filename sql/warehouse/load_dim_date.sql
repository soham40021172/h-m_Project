
-- =====================================================
-- Load Date Dimension
-- Date range: 2018-09-20 to 2020-09-22
-- =====================================================

INSERT INTO warehouse.dim_date (
    date_key,
    date_actual,
    calendar_year,
    calendar_quarter,
    month_number,
    month_name,
    week_number,
    day_of_month,
    day_of_week,
    day_name,
    is_weekend
)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER,
    d,
    EXTRACT(YEAR FROM d)::SMALLINT,
    EXTRACT(QUARTER FROM d)::SMALLINT,
    EXTRACT(MONTH FROM d)::SMALLINT,
    TO_CHAR(d, 'FMMonth'),
    EXTRACT(WEEK FROM d)::SMALLINT,
    EXTRACT(DAY FROM d)::SMALLINT,
    EXTRACT(ISODOW FROM d)::SMALLINT,
    TO_CHAR(d, 'FMDay'),
    EXTRACT(ISODOW FROM d) IN (6, 7)
FROM GENERATE_SERIES(
    DATE '2018-09-20',
    DATE '2020-09-22',
    INTERVAL '1 day'
) AS dates(d);
