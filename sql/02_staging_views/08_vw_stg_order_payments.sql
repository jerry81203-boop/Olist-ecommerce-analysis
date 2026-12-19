-- vw_stg_order_payments
-- 最近一次執行：2026-12-14 13:22（台北時間）
-- 已儲存查詢：(Classic) JOIN_payments、STAGE_payments

CREATE OR REPLACE VIEW `Olist_data.vw_stg_order_payments` AS
SELECT
    order_id,
    ROUND(SUM(payment_value), 2) AS payment_total,
    COUNT(DISTINCT payment_type) AS payment_methods_count,
    MAX(payment_installments) AS max_installments,
    ARRAY_AGG(payment_type ORDER BY payment_value DESC LIMIT 1)[OFFSET(0)] AS primary_payment_type
FROM `Olist_data.order_payments_data`
GROUP BY order_id;
