# Data source

**CRM Sales Opportunities**, Maven Analytics Data Playground
https://mavenanalytics.io/data-playground/crm-sales-opportunities

B2B sales pipeline data from a fictitious company (MavenTech) that sells computer hardware.
Files are kept exactly as exported, with the original data-quality issues, which are
fixed in `sql/01_clean.sql`.

| File | Rows | Contents |
| --- | --- | --- |
| sales_pipeline.csv | 8,800 | One row per opportunity: agent, product, account, stage, dates, value |
| accounts.csv | 85 | Customer companies: sector, size, location |
| products.csv | 7 | Product catalogue with list prices |
| sales_teams.csv | 35 | Agents, their managers and regional offices |
| data_dictionary.csv | 21 | Field descriptions |
