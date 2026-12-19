-- 13_delivery_day_and_review.sql
-- Purpose: Review score and 1-star rate by delay bucket (source of the "Day-4 Review Cliff").
-- Source:  vw_olist_order_mart

SELECT
    delay_bucket,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS order_share_pct,
    ROUND(AVG(avg_review_score), 2) AS mean_review_score,
    ROUND(100.0 * AVG(has_1_star_review), 2) AS one_star_rate_pct,
    ROUND(AVG(delivery_days), 1) AS avg_delivery_days
FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND avg_review_score IS NOT NULL
  AND delay_bucket != 'Not Delivered'
GROUP BY delay_bucket
ORDER BY
    CASE delay_bucket
        WHEN 'Early' THEN 1
        WHEN 'On Time' THEN 2
        WHEN 'Late 1-3 Days' THEN 3
        WHEN 'Late 4-7 Days' THEN 4
        WHEN 'Late 8+ Days' THEN 5
    END;
