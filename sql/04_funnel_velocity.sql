-- =============================================================
-- 04_funnel_velocity.sql — how fast deals move and when they die
-- =============================================================

-- name: velocity_by_outcome
SELECT deal_stage,
       COUNT(*)                         AS deals,
       ROUND(AVG(days_to_close), 1)     AS avg_days,
       MIN(days_to_close)               AS min_days,
       MAX(days_to_close)               AS max_days
FROM deals
WHERE is_closed = 1
GROUP BY deal_stage;

-- name: win_rate_by_days_in_pipeline
SELECT CASE
         WHEN days_to_close <= 7   THEN '1) 0-7 days'
         WHEN days_to_close <= 14  THEN '2) 8-14 days'
         WHEN days_to_close <= 30  THEN '3) 15-30 days'
         WHEN days_to_close <= 60  THEN '4) 31-60 days'
         WHEN days_to_close <= 90  THEN '5) 61-90 days'
         WHEN days_to_close <= 120 THEN '6) 91-120 days'
         ELSE                           '7) 120+ days'
       END                                               AS days_bucket,
       COUNT(*)                                          AS closed_deals,
       SUM(is_won)                                       AS won,
       ROUND(100.0 * SUM(is_won) / COUNT(*), 1)          AS win_rate_pct
FROM deals
WHERE is_closed = 1
GROUP BY days_bucket ORDER BY days_bucket;
