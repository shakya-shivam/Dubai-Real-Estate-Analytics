-- ============================================================================
-- Dubai Real Estate Analytics - Exploratory & Validation Queries (PostgreSQL)
-- Analytical SQL queries to validate market KPIs, top-performing areas,
-- and registration segment trends prior to Power BI visualization.
-- ============================================================================

-- 1. Year-over-Year Transaction Volume and Value (in Billions AED) by Deal Group
SELECT
    d.year,
    t.trans_group_en,
    COUNT(*) AS total_deals,
    ROUND(SUM(f.actual_worth) / 1000000000.0, 2) AS total_worth_bn_aed
FROM fact_transactions f
JOIN dim_date d ON f.date_key = d.date_key
JOIN dim_trans_type t ON f.trans_type_key = t.trans_type_key
GROUP BY d.year, t.trans_group_en
ORDER BY d.year DESC, total_worth_bn_aed DESC;

-- 2. Top 10 Dubai Areas by Sales Value and Average Price per Sq.m
SELECT
    a.area_name_en,
    COUNT(*) AS sales_count,
    ROUND(SUM(f.actual_worth) / 1000000000.0, 2) AS sales_worth_bn_aed,
    ROUND(AVG(f.meter_sale_price), 0) AS avg_price_per_sqm
FROM fact_transactions f
JOIN dim_area a ON f.area_id = a.area_id
JOIN dim_trans_type t ON f.trans_type_key = t.trans_type_key
WHERE t.trans_group_en = 'Sales'
GROUP BY a.area_name_en
ORDER BY sales_worth_bn_aed DESC
LIMIT 10;

-- 3. Year-over-Year Sales Trend: Existing vs. Off-Plan Properties
SELECT
    d.year,
    t.reg_type_en,
    COUNT(*) AS deals,
    ROUND(SUM(f.actual_worth) / 1000000000.0, 2) AS worth_bn_aed
FROM fact_transactions f
JOIN dim_date d ON f.date_key = d.date_key
JOIN dim_trans_type t ON f.trans_type_key = t.trans_type_key
WHERE t.trans_group_en = 'Sales'
GROUP BY d.year, t.reg_type_en
ORDER BY d.year, t.reg_type_en;