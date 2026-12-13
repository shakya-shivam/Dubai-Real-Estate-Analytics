-- ============================================================================
-- Dubai Real Estate Analytics - Continuous Date Dimension Backfill (PostgreSQL)
-- Populates missing calendar dates (e.g., weekends/holidays with no transactions)
-- between the earliest and latest dates in dim_date to support accurate
-- Power BI time-intelligence calculations.
-- ============================================================================

-- Generate an unbroken daily series and insert missing dates into dim_date
INSERT INTO dim_date (date_key, full_date, year, quarter, month_num, month_name, year_month)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT AS date_key,
    d::DATE AS full_date,
    EXTRACT(YEAR FROM d)::SMALLINT AS year,
    EXTRACT(QUARTER FROM d)::SMALLINT AS quarter,
    EXTRACT(MONTH FROM d)::SMALLINT AS month_num,
    TO_CHAR(d, 'Mon') AS month_name,
    TO_CHAR(d, 'YYYY-MM') AS year_month
FROM generate_series(
    (SELECT MIN(full_date) FROM dim_date),
    (SELECT MAX(full_date) FROM dim_date),
    INTERVAL '1 day'
) AS d
-- Skip existing dates to keep the backfill operation idempotent
ON CONFLICT (date_key) DO NOTHING;