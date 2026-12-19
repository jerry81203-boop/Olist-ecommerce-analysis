-- fanout_check
-- 最近一次執行：2026-12-14 13:43（台北時間）
-- 已儲存查詢：(Classic) fanout_check

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS fanout_check
FROM `Olist_data.vw_olist_order_mart`;
