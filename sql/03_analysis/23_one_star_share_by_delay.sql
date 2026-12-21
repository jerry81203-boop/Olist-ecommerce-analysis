-- 23_one_star_share_by_delay.sql
-- Purpose: Share of orders vs. share of all 1-star reviews by delivery timing (scale check for the Day-4 cliff).
-- Source:  vw_olist_order_mart
-- Sample:  delivered orders with delivery dates and a review (N = 95,824, same as 18_for_regression.sql)

-- (a) Orders, 1-star rate and share of all 1-star reviews by delay group
SELECT
    CASE
        WHEN delay_days <= 0 THEN '1. On or before estimate'
        WHEN delay_days BETWEEN 1 AND 3 THEN '2. 1-3 days late'
        WHEN delay_days BETWEEN 4 AND 7 THEN '3. 4-7 days late'
        ELSE '4. 8+ days late'
    END AS delay_group,
    COUNT(*) AS order_count,
    SUM(has_1_star_review) AS one_star_orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    ROUND(100.0 * AVG(has_1_star_review), 2) AS one_star_rate_pct,
    ROUND(100.0 * SUM(has_1_star_review) / SUM(SUM(has_1_star_review)) OVER (), 2) AS pct_of_all_one_star
FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND delay_days IS NOT NULL
  AND avg_review_score IS NOT NULL
GROUP BY delay_group
ORDER BY delay_group;

-- (b) Reach of a Day-2 delay alert: orders that end up 2+ days late
SELECT
    COUNTIF(delay_days >= 2) AS orders_2plus_days_late,
    ROUND(100.0 * COUNTIF(delay_days >= 2) / COUNT(*), 2) AS pct_of_orders,
    ROUND(100.0 * SUM(IF(delay_days >= 2, has_1_star_review, 0)) / SUM(has_1_star_review), 2) AS pct_of_all_one_star
FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND delay_days IS NOT NULL
  AND avg_review_score IS NOT NULL;
