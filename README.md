# Marketing ROI & Budget Reallocation Analysis

**Tools:** SQL Server · Excel · Power BI  
**Dataset:** 1,800 ad campaign records · 3 platforms · 5 industries · 7 countries · Jan–Dec 2024

---

## The Business Problem

Google Ads receives **57% of the total advertising budget** but generates only **41% of total revenue**.  
TikTok Ads receives **24% of the budget** but generates **37% of total revenue**.

This project investigates whether this allocation is justified, identifies the root cause of the inefficiency, and delivers a data-backed budget reallocation recommendation.

---

## Dashboard Preview

📄 [View Full Dashboard (PDF)](marketing_analysis_dashboard_preview.pdf)

### Page 1 — Executive Summary
![Executive Summary](screenshots/page1_executive_summary.png)

### Page 3 — Industry & Campaign Performance
![Campaign Deep Dive](screenshots/page3_campaign_deep_dive.png)

### Page 4 — Diminishing Returns Analysis
![Diminishing Returns](screenshots/page4_diminishing_returns.png)

### Page 5 — Budget Allocation: Current vs Proposed
![Budget Allocation](screenshots/page5_budget_allocation.png)

---

## Key Findings

### 1. Platform Efficiency Gap
| Platform | Spend Share | Revenue Share | Avg ROAS | Avg CPA |
|---|---|---|---|---|
| Google Ads | 57.2% | 40.7% | 4.11 | $64.06 |
| Meta Ads | 19.0% | 22.0% | 6.92 | $39.10 |
| TikTok Ads | 23.9% | 37.3% | 9.54 | $29.20 |

TikTok delivers **2.3x higher ROAS** than Google at **54% lower CPA**.

### 2. The Gap is Structural, Not Situational
Google underperforms across **all 4 campaign types** and **all 12 months of 2024**. This rules out seasonal effects or campaign-specific issues — it is a platform-level efficiency problem.

### 3. Diminishing Returns Exist on All Platforms
ROAS drops significantly as spend increases per campaign:

| Platform | Q1 ROAS | Q4 ROAS | Decline |
|---|---|---|---|
| Google Ads | 4.86 | 2.97 | 39% |
| Meta Ads | 7.89 | 4.33 | 45% |
| TikTok Ads | 12.81 | 5.88 | 54% |

CPA rises in parallel — Google's cost per acquisition climbs **70% in Q4** ($50.33 → $85.63).  
The efficiency sweet spot for each platform is Q2–Q3: **$3.5K–$12.4K** for Google, **$1.2K–$4.6K** for Meta, **$2.2K–$8.0K** for TikTok.

### 4. Industry Performance
TikTok Ads ranks #1 across **all 5 industries** (E-commerce, EdTech, Fintech, Healthcare, SaaS).  
Google Ads ranks last in all 5. The consistency across industries confirms this is a platform-level gap, not industry-specific.

---

## Recommendation

**Reallocate 20% of Google's budget to TikTok (Moderate scenario).**

| Platform | Current Share | Proposed Share |
|---|---|---|
| Google Ads | 57.2% | 45.7% |
| TikTok Ads | 23.9% | 35.3% |
| Meta Ads | 19.0% | 19.0% |

### Scenario Analysis
| Scenario | Budget Shift | Projected Revenue | Revenue Gain | Projected ROAS |
|---|---|---|---|---|
| Current | — | $54.18M | — | 4.88 |
| Conservative | 10% | $71.21M | +$17.02M | 6.41 |
| **Moderate** | **20%** | **$74.65M** | **+$20.46M** | **6.72** |
| Aggressive | 30% | $78.09M | +$23.91M | 7.03 |

**Why Moderate over Aggressive:** The Aggressive shift risks pushing TikTok campaigns into Q3–Q4 spend territory (above the ~$8K per-campaign ceiling), triggering its own 54% ROAS decline. The Moderate scenario balances upside with execution risk.

> **Assumption:** Revenue projections use Q2–Q3 average ROAS per platform (the efficiency sweet spot identified in the Diminishing Returns analysis): Google 4.31, Meta 6.92, TikTok 9.74. Meta uses its current average ROAS since its budget is unchanged.

---

## Project Structure

```
marketing-roi-budget-analysis/
├── SQL_Marketing_Analysis.sql       # 11 production SQL queries
├── 03_budget_model.xlsx             # 5-sheet Excel model
├── global_ads_performance.csv       # Raw dataset (1,800 rows)
├── spend_quartile_by_platform.csv   # Exported from SQL Q5, used in Power BI Page 4
├── marketing_analysis_dashboard_preview.pdf  # Full 5-page dashboard export
└── screenshots/                     # Individual page screenshots
```

---

## SQL Queries (11 total)

| Query | Description | Techniques Used |
|---|---|---|
| Q1 | Overall platform performance | GROUP BY, aggregations |
| Q2 | Budget share vs revenue share | CTE, SUM OVER window function |
| Q3 | Monthly ROAS trend by platform | Time-series, GROUP BY date |
| Q4 | Diminishing returns — overall | NTILE(4) |
| Q5 | ROAS by spend quartile per platform | NTILE(4) with PARTITION BY |
| Q6 | Revenue per click by platform | NULLIF division safety |
| Q7 | Conversion efficiency by platform | NULLIF division safety |
| Q8 | Platform × Industry ROAS breakdown | Multi-column GROUP BY |
| Q9 | Month-over-month spend vs revenue growth | LAG, PARTITION BY |
| Q10 | % of campaigns in bottom/top ROAS quartile | NTILE + CASE WHEN |
| Q11 | Top 5 and bottom 5 campaigns by ROAS per platform | RANK with PARTITION BY, UNION ALL |

---

## Excel Model (5 sheets)

| Sheet | Contents |
|---|---|
| Raw Data | Original CSV imported, untouched |
| Platform Summary | Pivot table, conditional formatting, ROAS bar chart |
| Scoring Model | Weighted scoring (ROAS 40%, CPA 30%, CTR 15%, Conv Rate 15%), scenario analysis |
| Diminishing Returns | Quartile table + line chart sourced from SQL Q5 |
| Budget Reallocation | Dynamic shift % input, Scenario Manager (Conservative / Moderate / Aggressive) |

---

## Power BI Dashboard (5 pages)

| Page | Title | Key Visuals |
|---|---|---|
| 1 | Executive Summary | 4 KPI cards, Avg ROAS bar chart, Spend vs Revenue share clustered bar |
| 2 | Platform Performance Analysis | ROAS & CPA by platform, ROAS by campaign type, Monthly ROAS trend |
| 3 | Industry & Campaign Performance | ROAS heatmap matrix, Highest & Lowest performing segments tables |
| 4 | Diminishing Returns Analysis | ROAS by spend quartile line chart, CPA by quartile, Spend ranges bar |
| 5 | Budget Allocation: Current vs Proposed | Scenario KPI cards, Revenue by scenario bar, Before/after budget stacked bar |

**DAX Measures:** Total Spend, Total Revenue, Avg ROAS, Avg CPA, Total Conversions, Spend Share %, Revenue Share %

---

## Dataset

**Source:** `global_ads_performance.csv`  
**Rows:** 1,800  
**Columns:** date, platform, campaign_type, industry, country, impressions, clicks, CTR, CPC, ad_spend, conversions, CPA, revenue, ROAS  
**Platforms:** Google Ads (720 campaigns), Meta Ads (630 campaigns), TikTok Ads (450 campaigns)  
**Industries:** E-commerce, EdTech, Fintech, Healthcare, SaaS  
**Countries:** USA, UK, India, Germany, Australia, Canada, UAE  
**Period:** January 2024 – December 2024

> **Note:** The dataset has an unequal number of campaigns per platform (Google 720, Meta 630, TikTok 450). TikTok's superior ROAS reflects genuine efficiency differences visible across all industries and campaign types, but the smaller sample size is a dataset limitation worth acknowledging.
