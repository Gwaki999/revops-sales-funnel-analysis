-- =============================================================
-- 07_pipeline_health.sql — is the open pipeline real?
-- "As of" date = last date in the data (2017-12-31)
-- =============================================================

-- name: open_pipeline_age
SELECT CASE
         WHEN deal_stage = 'Prospecting'                              THEN '0) Prospecting (not engaged)'
         WHEN julianday('2017-12-31') - julianday(engage_date) <= 30  THEN '1) 0-30 days'
         WHEN julianday('2017-12-31') - julianday(engage_date) <= 60  THEN '2) 31-60 days'
         WHEN julianday('2017-12-31') - julianday(engage_date) <= 90  THEN '3) 61-90 days'
         WHEN julianday('2017-12-31') - julianday(engage_date) <= 138 THEN '4) 91-138 days'
         ELSE                                                              '5) Older than any closed deal (138+ days)'
       END                               AS age_bucket,
       COUNT(*)                          AS open_deals,
       ROUND(SUM(list_price), 0)         AS value_at_list_price
FROM deals
WHERE deal_stage IN ('Engaging', 'Prospecting')
GROUP BY age_bucket ORDER BY age_bucket;

-- name: new_pipeline_by_quarter
-- Deals entering the funnel (engaged) per quarter — a leading indicator of revenue
SELECT engage_quarter, COUNT(*) AS deals_engaged
FROM deals
WHERE engage_date IS NOT NULL
GROUP BY engage_quarter ORDER BY engage_quarter;
