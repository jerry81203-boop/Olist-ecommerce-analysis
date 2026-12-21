-- 27_sample_funnel.sql
-- Purpose: Sample funnel from all orders to the analysis sample (explains N = 95,824 used in 18, 23-26).
-- Source:  vw_olist_order_mart

SELECT
    COUNT(*) AS all_orders,
    COUNTIF(order_status = 'delivered') AS delivered,
    COUNTIF(order_status = 'delivered' AND delay_days IS NOT NULL) AS delivered_with_dates,
    COUNTIF(order_status = 'delivered' AND delay_days IS NOT NULL
            AND avg_review_score IS NOT NULL) AS with_review,
    COUNTIF(order_status = 'delivered' AND delay_days IS NOT NULL
            AND avg_review_score IS NOT NULL AND freight_ratio IS NOT NULL
            AND gmv_total > 0
            AND shipping_scope IN ('Same State', 'Cross State')) AS regression_sample
FROM `Olist_data.vw_olist_order_mart`;
