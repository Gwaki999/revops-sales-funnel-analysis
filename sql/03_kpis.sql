-- =============================================================
-- 03_kpis.sql — headline numbers and the revenue trend
-- =============================================================

-- name: kpi_headline
SELECT ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0)                 AS revenue_won,
       SUM(is_won)                                                              AS deals_won,
       SUM(is_closed)                                                           AS deals_closed,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1)                           AS win_rate_pct,
       ROUND(AVG(CASE WHEN is_won = 1 THEN close_value END), 0)                 AS avg_deal_size,
       ROUND(100.0 * SUM(CASE WHEN is_won = 1 THEN close_value END)
             / SUM(CASE WHEN is_won = 1 THEN list_price END), 1)                AS pct_of_list_price
FROM deals;

-- name: revenue_by_month
SELECT close_month,
       ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0) AS revenue_won,
       SUM(is_won)                                              AS deals_won,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1)           AS win_rate_pct
FROM deals
WHERE is_closed = 1
GROUP BY close_month ORDER BY close_month;

-- name: revenue_by_month_of_quarter
-- Is revenue back-loaded into the last month of each quarter?
SELECT ((CAST(strftime('%m', close_date) AS INTEGER) - 1) % 3) + 1         AS month_of_quarter,
       ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0)            AS revenue_won,
       ROUND(100.0 * SUM(CASE WHEN is_won = 1 THEN close_value END)
             / (SELECT SUM(close_value) FROM deals WHERE is_won = 1), 1)   AS pct_of_revenue
FROM deals
WHERE is_won = 1 AND close_date >= '2017-04-01'   -- full quarters only (Q2–Q4 2017)
GROUP BY month_of_quarter ORDER BY month_of_quarter;
