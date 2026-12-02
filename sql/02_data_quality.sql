-- =============================================================
-- 02_data_quality.sql — profile the data before trusting any number
-- =============================================================

-- name: dq_summary
SELECT 'Opportunities'                                   AS check_name, COUNT(*) AS value FROM raw_sales_pipeline
UNION ALL SELECT 'Product names not in product table (raw)',
       COUNT(*) FROM raw_sales_pipeline WHERE product NOT IN (SELECT product FROM raw_products)
UNION ALL SELECT 'Product names not in product table (after cleaning)',
       COUNT(*) FROM pipeline WHERE product NOT IN (SELECT product FROM products)
UNION ALL SELECT 'Misspelled sector rows fixed (technolgy)',
       COUNT(*) FROM raw_accounts WHERE sector = 'technolgy'
UNION ALL SELECT 'Deals with no account',            COUNT(*) FROM pipeline WHERE account IS NULL
UNION ALL SELECT '  of which still open',            COUNT(*) FROM pipeline WHERE account IS NULL AND deal_stage IN ('Engaging','Prospecting')
UNION ALL SELECT 'Prospecting deals with no engage date', COUNT(*) FROM pipeline WHERE deal_stage = 'Prospecting' AND engage_date IS NULL
UNION ALL SELECT 'Closed deals missing close value',  COUNT(*) FROM pipeline WHERE deal_stage IN ('Won','Lost') AND close_value IS NULL
UNION ALL SELECT 'Agents on the team with zero deals',
       COUNT(*) FROM sales_teams WHERE sales_agent NOT IN (SELECT DISTINCT sales_agent FROM pipeline);

-- name: dq_stage_counts
SELECT deal_stage, COUNT(*) AS deals
FROM pipeline GROUP BY deal_stage ORDER BY deals DESC;
