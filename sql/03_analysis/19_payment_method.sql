-- 19_payment_method.sql
-- Purpose: Order share, GMV share, AOV and cancellation rate by primary payment type.
-- Source:  vw_olist_order_mart

SELECT
    primary_payment_type,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS order_share_pct,
    ROUND(SUM(gmv_total), 2) AS total_gmv,
    ROUND(100.0 * SUM(gmv_total) / SUM(SUM(gmv_total)) OVER (), 2) AS gmv_share_pct,
    ROUND(AVG(gmv_total), 2) AS aov,
    ROUND(APPROX_QUANTILES(gmv_total, 100)[OFFSET(50)], 2) AS median_order_value,
    ROUND(100.0 * AVG(IF(order_status = 'canceled', 1, 0)), 2) AS cancel_rate_pct
FROM `Olist_data.vw_olist_order_mart`
WHERE primary_payment_type IS NOT NULL
  AND gmv_total IS NOT NULL
GROUP BY primary_payment_type
ORDER BY total_gmv DESC;
