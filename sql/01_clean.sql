-- =============================================================
-- 01_clean.sql — turn the raw CRM export into analysis-ready tables
-- Raw CSVs are loaded as-is into raw_* tables by analysis/run_analysis.py
-- =============================================================

-- Data-quality fixes found during profiling:
--   1. 'GTXPro' in the pipeline does not match 'GTX Pro' in the product table
--   2. Sector 'technolgy' is misspelled
--   3. Blank strings stand in for NULLs (account, dates, close_value)

DROP TABLE IF EXISTS products;
CREATE TABLE products AS
SELECT product, series, CAST(sales_price AS REAL) AS list_price
FROM raw_products;

DROP TABLE IF EXISTS accounts;
CREATE TABLE accounts AS
SELECT account,
       CASE sector WHEN 'technolgy' THEN 'technology' ELSE sector END AS sector,
       CAST(year_established AS INTEGER) AS year_established,
       CAST(revenue AS REAL)             AS revenue_musd,
       CAST(employees AS INTEGER)        AS employees,
       office_location,
       NULLIF(subsidiary_of, '')         AS subsidiary_of
FROM raw_accounts;

DROP TABLE IF EXISTS sales_teams;
CREATE TABLE sales_teams AS
SELECT sales_agent, manager, regional_office FROM raw_sales_teams;

DROP TABLE IF EXISTS pipeline;
CREATE TABLE pipeline AS
SELECT opportunity_id,
       sales_agent,
       CASE product WHEN 'GTXPro' THEN 'GTX Pro' ELSE product END AS product,
       NULLIF(account, '')                         AS account,
       deal_stage,
       NULLIF(engage_date, '')                     AS engage_date,
       NULLIF(close_date, '')                      AS close_date,
       CAST(NULLIF(close_value, '') AS REAL)       AS close_value
FROM raw_sales_pipeline;

-- One wide, joined view that every analysis query reads from
DROP VIEW IF EXISTS deals;
CREATE VIEW deals AS
SELECT p.*,
       t.manager,
       t.regional_office,
       pr.series,
       pr.list_price,
       a.sector,
       CASE WHEN p.deal_stage IN ('Won', 'Lost') THEN 1 ELSE 0 END             AS is_closed,
       CASE WHEN p.deal_stage = 'Won' THEN 1 ELSE 0 END                        AS is_won,
       CAST(julianday(p.close_date) - julianday(p.engage_date) AS INTEGER)    AS days_to_close,
       strftime('%Y', p.close_date) || '-Q' ||
         ((CAST(strftime('%m', p.close_date) AS INTEGER) + 2) / 3)            AS close_quarter,
       strftime('%Y-%m', p.close_date)                                         AS close_month,
       strftime('%Y', p.engage_date) || '-Q' ||
         ((CAST(strftime('%m', p.engage_date) AS INTEGER) + 2) / 3)           AS engage_quarter
FROM pipeline p
LEFT JOIN sales_teams t ON t.sales_agent = p.sales_agent
LEFT JOIN products   pr ON pr.product    = p.product
LEFT JOIN accounts    a ON a.account     = p.account;
