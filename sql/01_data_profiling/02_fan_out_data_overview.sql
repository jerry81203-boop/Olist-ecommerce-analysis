-- 02_fan_out_data_overview.sql
-- Purpose: Check row fan-out in item, payment and review tables (rows per order) before joining them to orders.
-- Source:  order_items_data, order_payments_data, order_review_data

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
