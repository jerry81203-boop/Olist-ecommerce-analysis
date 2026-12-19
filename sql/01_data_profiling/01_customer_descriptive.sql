-- customer_descriptive
-- 最近一次執行：2026-12-14 11:30（台北時間）
-- 已儲存查詢：customer_descriptive、(Classic) 2026-12-14 11:31:21

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    COUNT(DISTINCT o.customer_id) AS unique_order_customer_ids,
    COUNT(DISTINCT c.customer_unique_id) AS unique_real_customers,
    ROUND(100.0 * (1 - COUNT(DISTINCT c.customer_unique_id) / COUNT(DISTINCT o.order_id)), 2) AS repeat_order_rate_pct
FROM `Olist_data.order_data` AS o
LEFT JOIN `Olist_data.customers_dataset` AS c
    ON o.customer_id = c.customer_id;
