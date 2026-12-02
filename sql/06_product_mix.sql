-- =============================================================
-- 06_product_mix.sql — where the money actually comes from
-- =============================================================

-- name: by_product
SELECT product, series, list_price,
       SUM(is_won)                                                   AS won_deals,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1)                AS win_rate_pct,
       ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0)      AS revenue_won,
       ROUND(100.0 * SUM(CASE WHEN is_won = 1 THEN close_value END)
             / (SELECT SUM(close_value) FROM deals WHERE is_won = 1), 1)   AS pct_of_revenue,
       ROUND(100.0 * SUM(is_won)
             / (SELECT SUM(is_won) FROM deals), 1)                   AS pct_of_wins
FROM deals WHERE is_closed = 1
GROUP BY product, series, list_price ORDER BY revenue_won DESC;

-- name: by_sector
SELECT COALESCE(sector, '(no account)')                          AS sector,
       SUM(is_closed)                                            AS closed_deals,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1)            AS win_rate_pct,
       ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0)  AS revenue_won
FROM deals WHERE is_closed = 1
GROUP BY sector ORDER BY revenue_won DESC;
