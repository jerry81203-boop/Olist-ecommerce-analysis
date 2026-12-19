-- vw_stg_order_items
-- 最近一次執行：2026-12-14 13:14（台北時間）
-- 已儲存查詢：(Classic) JOIN_items_categories

CREATE OR REPLACE VIEW `Olist_data.vw_stg_order_items` AS
SELECT
    oi.order_id,
    COUNT(*) AS item_count,
    ROUND(SUM(oi.price), 2) AS items_subtotal,
    ROUND(SUM(oi.freight_value), 2) AS freight_total,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS gmv_total,
    ARRAY_AGG(
        COALESCE(t.string_field_1, p.product_category_name, 'unknown')
        IGNORE NULLS ORDER BY oi.price DESC LIMIT 1
    )[SAFE_OFFSET(0)] AS primary_category_en,
    ARRAY_AGG(
        COALESCE(t.string_field_0, p.product_category_name, 'unknown')
        IGNORE NULLS ORDER BY oi.price DESC LIMIT 1
    )[SAFE_OFFSET(0)] AS primary_category_pt,
    ARRAY_AGG(
        oi.seller_id
        IGNORE NULLS ORDER BY oi.price DESC LIMIT 1
    )[SAFE_OFFSET(0)] AS primary_seller_id
FROM `Olist_data.order_items_data` AS oi
LEFT JOIN `Olist_data.products_data` AS p USING (product_id)
LEFT JOIN `Olist_data.category_name_translation` AS t
    ON p.product_category_name = t.string_field_0
GROUP BY oi.order_id;
