-- product_late_delivery
-- 最近一次執行：2026-12-14 14:03（台北時間）
-- 已儲存查詢：(Classic) product*late_delivery

SELECT
    primary_category,
    COUNT(*) AS order_count,
    ROUND(AVG(delay_days), 2) AS mean_delay_days,
    ROUND(STDDEV(delay_days), 2) AS sd_delay_days,
    APPROX_QUANTILES(delay_days, 100)[OFFSET(50)] AS median_delay_days,
    ROUND(100.0 * AVG(IF(delay_days > 0, 1, 0)), 2) AS late_rate_pct
FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND delay_days IS NOT NULL
  AND primary_category != 'unknown'
GROUP BY primary_category
ORDER BY order_count DESC
LIMIT 12;
