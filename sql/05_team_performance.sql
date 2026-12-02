-- =============================================================
-- 05_team_performance.sql — regions, managers, agents
-- =============================================================

-- name: by_region
SELECT regional_office,
       COUNT(DISTINCT sales_agent)                               AS active_agents,
       SUM(is_closed)                                            AS closed_deals,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1)            AS win_rate_pct,
       ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0)  AS revenue_won
FROM deals WHERE is_closed = 1
GROUP BY regional_office ORDER BY revenue_won DESC;

-- name: by_manager
SELECT manager, regional_office,
       COUNT(DISTINCT sales_agent)                               AS active_agents,
       ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1)            AS win_rate_pct,
       ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0)  AS revenue_won
FROM deals WHERE is_closed = 1
GROUP BY manager, regional_office ORDER BY revenue_won DESC;

-- name: by_agent
WITH agent AS (
  SELECT sales_agent, manager, regional_office,
         SUM(is_closed)                                            AS closed_deals,
         SUM(is_won)                                               AS won_deals,
         ROUND(100.0 * SUM(is_won) / SUM(is_closed), 1)            AS win_rate_pct,
         ROUND(SUM(CASE WHEN is_won = 1 THEN close_value END), 0)  AS revenue_won,
         ROUND(AVG(CASE WHEN is_won = 1 THEN close_value END), 0)  AS avg_won_deal
  FROM deals WHERE is_closed = 1
  GROUP BY sales_agent, manager, regional_office
)
SELECT agent.*,
       ROUND(100.0 * revenue_won / (SELECT SUM(revenue_won) FROM agent), 1) AS pct_of_company_revenue,
       RANK() OVER (ORDER BY revenue_won DESC)                             AS revenue_rank
FROM agent ORDER BY revenue_won DESC;

-- name: agents_without_deals
SELECT t.sales_agent, t.manager, t.regional_office
FROM sales_teams t
LEFT JOIN pipeline p ON p.sales_agent = t.sales_agent
WHERE p.opportunity_id IS NULL
ORDER BY t.regional_office, t.manager;
