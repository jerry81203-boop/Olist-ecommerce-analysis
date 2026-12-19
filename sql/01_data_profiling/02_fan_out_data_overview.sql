-- fan_out_data_overview
-- 最近一次執行：2026-12-14 11:56（台北時間）
-- 已儲存查詢：(Classic) fan_out_data_overview

SELECT
    'order_items' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS extra_rows_causing_fanout
FROM `Olist_data.order_items_data`

UNION ALL

SELECT
    'order_payments' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS extra_rows_causing_fanout
FROM `Olist_data.order_payments_data`

UNION ALL

SELECT
    'order_reviews' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS extra_rows_causing_fanout
FROM `Olist_data.order_review_data`;
