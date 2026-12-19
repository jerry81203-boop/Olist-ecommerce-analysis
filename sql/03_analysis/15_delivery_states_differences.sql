-- 15_delivery_states_differences.sql
-- Purpose: Top 10 customer states (500+ orders) ranked by late-delivery rate, with GMV and 1-star rate.
-- Source:  vw_olist_order_mart

WITH state_metrics AS (
    SELECT
        customer_state,
        COUNT(*) AS order_count,
        ROUND(SUM(gmv_total), 2) AS total_gmv,
        ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
        ROUND(100.0 * AVG(IF(delay_days > 0, 1, 0)), 2) AS late_rate_pct,
        ROUND(AVG(avg_review_score), 2) AS mean_review_score,
        ROUND(100.0 * AVG(has_1_star_review), 2) AS one_star_rate_pct
    FROM `Olist_data.vw_olist_order_mart`
    WHERE order_status = 'delivered'
      AND avg_review_score IS NOT NULL
    GROUP BY customer_state
    HAVING COUNT(*) >= 500
)
SELECT
    RANK() OVER (ORDER BY late_rate_pct DESC) AS late_risk_rank,
    customer_state,
    order_count,
    total_gmv,
    avg_delivery_days,
    late_rate_pct,
    mean_review_score,
    one_star_rate_pct
FROM state_metrics
ORDER BY late_risk_rank
LIMIT 10;
