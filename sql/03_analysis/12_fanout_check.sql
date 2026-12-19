-- 12_fanout_check.sql
-- Purpose: Validate that the mart has exactly one row per order (no join fan-out).
-- Source:  vw_olist_order_mart

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS fanout_check
FROM `Olist_data.vw_olist_order_mart`;
