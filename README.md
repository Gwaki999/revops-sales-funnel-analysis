# RevOps Sales Funnel Analysis

**SQL analysis, an interactive dashboard and a VP-of-Sales memo built from 8,800 B2B CRM opportunities.**

🔗 **Live dashboard:** [https://gwaki999.github.io/revops-sales-funnel-analysis/](https://gwaki999.github.io/revops-sales-funnel-analysis/)
📄 **Recommendations memo:** [`reports/vp_sales_memo.md`](reports/vp_sales_memo.md)

---

## The business question

MavenTech, a B2B computer hardware seller, tracks its sales in a CRM but can't see what's driving performance. As a Revenue Operations analyst, I set out to answer:

1. Where does revenue come from: which teams, agents and products?
2. How fast do deals move, and when are they won or lost?
3. Is the open pipeline real enough to forecast from?
4. What should sales leadership change next quarter?

## Headline findings

| | Finding |
| --- | --- |
| ⚠️ | **81% of the open pipeline is stale.** 1,291 "Engaging" deals are older than any deal that has ever closed (138 days), about $3.2M of inflated forecast. |
| ⚠️ | **New deal flow fell 58% in Q4** (2,770 → 1,165 deals engaged), a direct risk to Q1 revenue. |
| 📊 | **Win rate is flat everywhere (61–65%).** Revenue differences come from deal volume and product mix, not closing skill. |
| ⏱️ | **42% of closed deals end within 14 days at a 55% win rate.** Deals that survive past day 14 win 66–76%. |
| 📦 | **MG Special is 18.7% of wins but 0.4% of revenue.** Three products bring in 83.6% of revenue. |
| 📅 | **37% of revenue lands in the last month of each quarter**, versus 22% in the first. |

The memo turns these into six actions, each with an owner and a metric to track.

## Dashboard

[`docs/index.html`](docs/index.html) is a single-page interactive dashboard with no external libraries:

- **Filters:** region and product. Every number and chart recalculates.
- **KPIs:** revenue, win rate, average deal, median sales cycle, open pipeline and stale share.
- **Charts:** monthly revenue, win rate by days in pipeline, revenue by product, open pipeline by age, new pipeline per quarter, and revenue by agent.
- **Agent table:** sortable by any column.
- **Design:** hover tooltips on every bar, dark mode, mobile layout. Blue shows normal data; orange flags risk.

## How it's built

```
data/raw/            4 CRM tables exported as CSV (accounts, products, sales_teams, sales_pipeline)
sql/01_clean.sql     data cleaning + a joined `deals` view
sql/02–07_*.sql      15 named analysis queries (KPIs, velocity, team, product, pipeline health)
analysis/run_analysis.py   loads CSVs into SQLite, runs every query, saves results + dashboard data
outputs/*.csv        the result of every query
docs/                the dashboard (served by GitHub Pages)
reports/             the recommendations memo
```

**Tools:** SQL (SQLite: CTEs, window functions, CASE bucketing, date arithmetic), Python standard library only, and HTML/CSS/JavaScript with hand-built SVG charts.

### Data cleaning

Profiling (`sql/02_data_quality.sql`) found and fixed:

- `GTXPro` vs `GTX Pro`: 1,480 deals didn't match the product table
- Sector typo `technolgy` → `technology`
- Blank strings used instead of NULLs for accounts, dates and values
- 1,425 open deals with no account, and 5 agents with no deals: flagged as CRM process issues in the memo

### Example query: win rate by time in pipeline

```sql
SELECT CASE
         WHEN days_to_close <= 7   THEN '1) 0-7 days'
         WHEN days_to_close <= 14  THEN '2) 8-14 days'
         WHEN days_to_close <= 30  THEN '3) 15-30 days'
         ...
       END                                       AS days_bucket,
       COUNT(*)                                  AS closed_deals,
       ROUND(100.0 * SUM(is_won) / COUNT(*), 1)  AS win_rate_pct
FROM deals
WHERE is_closed = 1
GROUP BY days_bucket;
```

## Run it yourself

No packages to install, just Python 3.9+.

```bash
python analysis/run_analysis.py      # rebuilds outputs/*.csv and docs/data.js
```

Then open `docs/index.html` in any browser.

To explore the database directly, open `outputs/crm.db` in the free [DB Browser for SQLite](https://sqlitebrowser.org/) and query the `deals` view.

## Data source

[CRM Sales Opportunities](https://mavenanalytics.io/data-playground/crm-sales-opportunities) from the Maven Analytics Data Playground: B2B sales pipeline data for a **fictitious** company. Used here for portfolio and educational purposes.

## Author

**Gwakisa Ponesya Kaminyoge**: business development and revenue operations, turning sales data into decisions.
[LinkedIn](https://tz.linkedin.com/in/gwakisaponesya)
