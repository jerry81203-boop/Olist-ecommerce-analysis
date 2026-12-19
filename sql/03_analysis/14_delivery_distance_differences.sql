-- 14_delivery_distance_differences.sql
-- Purpose: Compare same-state vs. cross-state shipments: handling time, transit time, late rate and 1-star rate.
-- Source:  vw_olist_order_mart

SELECT
    shipping_scope,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS order_share_pct,
    ROUND(AVG(seller_handling_days), 2) AS avg_seller_handling_days,
    ROUND(AVG(carrier_transit_days), 2) AS avg_carrier_transit_days,
    ROUND(100.0 * AVG(IF(delay_days > 0, 1, 0)), 2) AS late_delivery_rate_pct,
    ROUND(AVG(avg_review_score), 2) AS mean_review_score,
    ROUND(100.0 * AVG(has_1_star_review), 2) AS one_star_rate_pct
FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND shipping_scope IN ('Same State', 'Cross State')
  AND avg_review_score IS NOT NULL
GROUP BY shipping_scope;
