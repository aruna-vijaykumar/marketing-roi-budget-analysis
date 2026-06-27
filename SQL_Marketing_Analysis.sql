CREATE DATABASE marketing_analytics;
USE marketing_analytics;

SELECT TOP 5*
FROM ad_performance;

SELECT COUNT(*)
FROM ad_performance;

SP_HELP ad_performance;

-- Q1: Overall performance by platform
SELECT platform, 
	COUNT(*) AS total_campaigns,
	ROUND(SUM(ad_spend), 2) AS total_spend,
	ROUND(SUM(revenue), 2) AS total_revenue,
	ROUND(AVG(ROAS), 2) AS avg_ROAS,
	ROUND(AVG(CPA), 2) AS avg_CPA,
	ROUND(AVG(CTR), 4) AS avg_CTR,
	ROUND(SUM(conversions), 0) AS total_conversions
FROM ad_performance
GROUP BY platform
ORDER BY total_spend DESC;

-- Q2 Budget share vs Revenue share
WITH platform_totals AS (
	SELECT platform,
	SUM(ad_spend) AS spend,
	SUM(revenue) AS revenue
	FROM ad_performance
	GROUP BY platform
)

SELECT platform, 
	ROUND(100*spend/SUM(spend) OVER(), 2) AS spend_share_pct,
	ROUND(100*revenue/SUM(revenue) OVER(), 2) AS revenue_share_pct
FROM platform_totals
ORDER BY revenue_share_pct

-- TIME SERIES ANALYSIS

-- Q3 Monthly trend by platform
SELECT platform, YEAR(date) AS yr, MONTH(date) AS mnth,
	ROUND(AVG(ROAS), 2) AS avg_roas
FROM ad_performance
GROUP BY platform, YEAR(date), MONTH(date)
ORDER BY platform, yr, mnth;

-- Q4 Does higher spend lead to lower ROAS? (Dimishing returns)
WITH spends_groups AS (
	SELECT *, NTILE(4) OVER (
		ORDER BY ad_spend) AS spend_quartile
	FROM ad_performance
)

SELECT spend_quartile, 
	ROUND(AVG(ad_spend), 2) AS avg_spend,
	ROUND(AVG(ROAS), 2) AS avg_roas
FROM spends_groups
GROUP BY spend_quartile
ORDER BY spend_quartile;

-- Q5 ROAS by spend quartile per platform
WITH spend_quartiles AS (
	SELECT *,
		NTILE(4) OVER (PARTITION BY platform ORDER BY ad_spend ASC) AS spend_quartile
	FROM ad_performance
)
SELECT platform, spend_quartile, 
	COUNT(*) AS campaigns,
	ROUND(MIN(ad_spend), 2) AS min_spend, 
	ROUND(MAX(ad_spend), 2) AS max_spend,
	ROUND(AVG(ad_spend), 2) AS avg_spend,
	ROUND(AVG(ROAS), 2) AS avg_ROAS,
	ROUND(AVG(CPA), 2) AS avg_CPA,
	ROUND(AVG(CTR), 2) AS avg_CTR,        
    ROUND(SUM(revenue), 2) AS total_revenue,       
    SUM(conversions) AS total_conversions  
FROM spend_quartiles
GROUP BY platform, spend_quartile
ORDER BY platform, spend_quartile;

-- CORRELATION EXPLORATION

-- Q6 Revenue generated per click
SELECT platform, ROUND(SUM(revenue)/NULLIF(SUM(clicks),0), 2) AS revenue_per_click
FROM ad_performance
GROUP BY platform
ORDER BY revenue_per_click DESC;

-- Q7 Conversion Efficiency
SELECT platform, 
	ROUND(100*SUM(conversions)/NULLIF(SUM(clicks),0), 2) AS conversion_rate_pct
FROM ad_performance
GROUP BY platform
ORDER BY conversion_rate_pct DESC;

-- Segmentation Analysis

-- Q8 Best Platform x Industry combination
SELECT platform, industry,
	ROUND(AVG(ROAS), 2) AS avg_ROAS,
	ROUND(SUM(revenue), 2) AS total_revenue
FROM ad_performance
GROUP BY platform, industry
ORDER BY avg_ROAS DESC

-- Q9 Month-over-month spend growth vs revenue growth
WITH monthly AS (
	SELECT platform, 
		FORMAT(date, 'yyyy-MM') AS month,
		SUM(ad_spend) AS monthly_spend,
		SUM(revenue) AS monthly_revenue
		FROM ad_performance
		GROUP BY platform, FORMAT(date, 'yyyy-MM')
),
with_lag AS (
	SELECT platform, month, monthly_spend, monthly_revenue,
		LAG(monthly_spend) OVER (PARTITION BY platform ORDER BY month) AS prev_spend,
		LAG(monthly_revenue) OVER (PARTITION BY platform ORDER BY month) AS prev_revenue
	FROM monthly
)
SELECT platform, month,
	ROUND(monthly_spend, 2) AS spend,
	ROUND(monthly_revenue, 2) AS revenue,
	ROUND(100*(monthly_spend-prev_spend)/NULLIF(prev_spend,0), 2) AS spend_growth_pct,
	ROUND(100*(monthly_revenue-prev_revenue)/NULLIF(prev_revenue,0), 2) AS revenue_growth_pct,
	ROUND(
		(100*(monthly_revenue-prev_revenue)/NULLIF(prev_revenue,0)) -
		(100*(monthly_spend-prev_spend)/NULLIF(prev_spend,0)), 2) AS revenue_vs_spend_growth_gap
FROM with_lag
WHERE prev_spend IS NOT NULL
ORDER BY platform, month;

-- Q10 % of each platform's campaigns falling in bottom ROAS quartile overall
WITH overall_quartile AS (
	SELECT *,
		NTILE(4) OVER (ORDER BY ROAS) AS overall_ROAS_quartile
	FROM ad_performance
)
SELECT platform,
	COUNT(*) AS total_campaigns,
	COUNT(CASE WHEN overall_ROAS_quartile=1 THEN 1 END) AS bottom_quartile_count,
	COUNT(CASE WHEN overall_ROAS_quartile=4 THEN 1 END) AS top_quartile_count,
	ROUND(100*COUNT(CASE WHEN overall_ROAS_quartile=1 THEN 1 END)/COUNT(*), 2) AS bottom_quartile_pct,
	ROUND(100*COUNT(CASE WHEN overall_ROAS_quartile=4 THEN 1 END)/COUNT(*), 2) AS top_quartile_pct
FROM overall_quartile
GROUP BY platform
ORDER BY bottom_quartile_pct DESC;

-- Q11 Top 5 and bottom 5 campaigns by ROAS per platform
WITH ranked AS (
	SELECT *,
		RANK() OVER (PARTITION BY platform ORDER BY ROAS DESC) AS roas_rank_desc,
		RANK() OVER (PARTITION BY platform ORDER by ROAS ASC) AS roas_rank_asc
	FROM ad_performance
)
SELECT 'Top 5' AS category,
	platform, campaign_type, industry, country,
	ROUND(ad_spend, 2) AS ad_spend,
	ROUND(ROAS, 2) AS ROAS
FROM ranked WHERE roas_rank_asc<=5
UNION ALL
SELECT 'Bottom 5' AS category,
	platform, campaign_type, industry, country,
	ROUND(ad_spend, 2) AS ad_spend,
	ROUND(ROAS, 2) AS ROAS
FROM ranked WHERE roas_rank_desc<=5
ORDER BY platform, category DESC, ROAS DESC;