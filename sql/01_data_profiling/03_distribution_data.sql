-- distribution_data
-- 最近一次執行：2026-12-14 12:02（台北時間）
-- 已儲存查詢：(Classic) distribution_data

SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_total,
    COUNTIF(order_delivered_customer_date IS NULL) AS missing_delivery_date,
    COUNTIF(DATE(order_delivered_customer_date) < DATE(order_purchase_timestamp)) AS delivered_before_purchase
FROM `Olist_data.order_data`
GROUP BY order_status
ORDER BY order_count DESC;
