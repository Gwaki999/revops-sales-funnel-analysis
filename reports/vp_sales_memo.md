# Memo: Sales performance review and recommendations

**To:** VP of Sales, MavenTech
**From:** Gwakisa Ponesya Kaminyoge, Revenue Operations
**Data:** 8,800 CRM opportunities, Oct 2016 – Dec 2017 (as of 31 Dec 2017)
**Dashboard:** `docs/index.html` · **Queries:** `sql/`

---

## Bottom line

2017 closed **$10.0M** from 4,238 won deals at a **63.2% win rate**. Win rate is healthy and the same across every team, so it is not where the opportunity lies. The two biggest risks are an **inflated pipeline** (81% of open deals are effectively dead) and a **58% drop in new deals in Q4**, which will show up as weak Q1 2018 revenue. The biggest opportunities are in **pipeline hygiene, deal volume and product focus**.

## Key findings

| # | Finding | Evidence |
| --- | --- | --- |
| 1 | **The open pipeline is mostly stale.** | 1,291 of 1,589 "Engaging" deals (81%) have been open longer than 138 days, the longest any closed deal has ever taken. They represent about $3.2M of the $3.9M engaging pipeline at list price. |
| 2 | **New deal flow collapsed in Q4.** | Deals entering the funnel: 2,388 (Q2) → 2,770 (Q3) → 1,165 (Q4), a 58% drop quarter on quarter. Average sales cycle is 52 days for won deals, so this hits Q1 2018 directly. |
| 3 | **Win rate is not the lever.** | Every region (62.6–63.9%), manager (62.1–64.4%) and sector (61.2–64.8%) wins at nearly the same rate. Revenue differences come from deal volume and product mix. |
| 4 | **The top agent wins through volume and mix, not win rate.** | Darcel Schlecht brings in $1.15M (11.5% of company revenue, 2.4× the #2 agent) at a 63.1% win rate. They closed 553 deals versus a team median of 220, with an average won deal of $3,304 versus $2,361 company-wide. |
| 5 | **Losses happen fast.** | 42% of closed deals end within 14 days, and those win only 55%. Deals that survive past day 14 win 66–76%. |
| 6 | **Low-value product eats rep time.** | MG Special ($55) is 18.7% of all wins but 0.4% of revenue. GTX Pro, GTX Plus Pro and MG Advanced bring in 83.6% of revenue. |
| 7 | **Revenue is back-loaded.** | 37% of Q2–Q4 revenue closed in the last month of the quarter versus 21.5% in the first month. |
| 8 | **Unused capacity.** | 5 of 35 agents (one each under five of the six managers) have no deals in the CRM. |

Pricing discipline is strong: won deals close at 99.8% of list price, so discounting is not a problem.

## Recommendations

1. **Clean the pipeline this month.** Introduce a rule that auto-flags any deal open more than 120 days and closes it as lost after manager review at 138 days. Re-baseline the Q1 forecast on the roughly 300 deals still inside a normal sales cycle.
   *Owner: RevOps + managers · Measure: % of pipeline older than 138 days (target < 10%).*

2. **Rebuild top-of-funnel now.** Set a weekly new-opportunity target per agent based on Q3 levels (about 2,770 per quarter across the team), and review it in every weekly forecast call. Onboard the 5 agents with no deals onto active territories first.
   *Measure: deals engaged per week; Q1 2018 engagements ≥ Q3 2017 level.*

3. **Add a 14-day qualification gate.** Require a qualification checklist (budget, decision-maker, timeline) by day 14. Deals that can't pass it are closed early, freeing time for deals that win 66–76% of the time.
   *Measure: win rate on deals past day 14; average active deals per agent.*

4. **Copy what the top agent does.** Shadow Darcel Schlecht's deal sourcing and product mix and turn it into a playbook. Also cover the key-person risk: one agent carries 11.5% of revenue.
   *Measure: median closed deals per agent; average won deal size.*

5. **Focus selling time on high-value products.** Move MG Special to a self-serve or bundled offer (attach it to MG Advanced deals). Direct prospecting at GTX Pro, GTX Plus Pro and MG Advanced.
   *Measure: revenue per won deal; share of wins from top three products.*

6. **Smooth the quarter.** Track pipeline coverage for the next month at the start of each month and pull forward deals that are ready, to reduce the end-of-quarter rush.
   *Measure: first-month share of quarterly revenue (target > 28%).*

## Data notes

- Fixed during cleaning: product name `GTXPro` → `GTX Pro` (1,480 rows), sector `technolgy` → `technology`.
- 1,425 open deals have no account attached. All of them are open deals, so closed-deal analysis is unaffected, but open deals should require an account in the CRM.
- 500 Prospecting deals have no engage date by design (not yet engaged).
- Q1 2017 win rate (82%) is inflated by the data window: the export starts in Oct 2016, so early losses before that are missing. Trend comparisons use Q2–Q4 2017.
- The dataset is fictitious (Maven Analytics). The method applies to any CRM export with the same fields.
