-- 11_vw_olist_order_mart.sql
-- Purpose: Order-level analytical mart joining all staging views with customer and seller geography (one row per order).
-- Source:  vw_stg_* views, customers_dataset, sellers_data

CREATE OR REPLACE VIEW `Olist_data.vw_olist_order_mart` AS
SELECT
    -- orders and delivery
    o.order_id,
    c.customer_unique_id,
    o.order_status,
    o.purchase_date,
    o.purchase_month,
    o.delivery_days,
    o.seller_handling_days,
    o.carrier_transit_days,
    o.delay_days,
    o.delay_bucket,

    -- geological info
    c.customer_state,
    s.seller_state AS primary_seller_state,
    IF(c.customer_state = s.seller_state, 'Same State', 'Cross State') AS shipping_scope,

    -- products and prices
    oi.primary_category_en AS primary_category,
    oi.item_count,
    oi.items_subtotal,
    oi.freight_total,
    oi.gmv_total,
    ROUND(SAFE_DIVIDE(oi.freight_total, oi.gmv_total), 4) AS freight_ratio,

    -- payment
    op.primary_payment_type,
    op.payment_total,
    op.max_installments,

    -- reviews
    r.avg_review_score,
    r.has_1_star_review

FROM `Olist_data.vw_stg_orders_logistics` AS o
LEFT JOIN `Olist_data.customers_dataset` AS c USING (customer_id)
LEFT JOIN `Olist_data.vw_stg_order_items` AS oi USING (order_id)
LEFT JOIN `Olist_data.vw_stg_order_payments` AS op USING (order_id)
LEFT JOIN `Olist_data.vw_stg_order_reviews` AS r USING (order_id)
LEFT JOIN `Olist_data.sellers_data` AS s
    ON oi.primary_seller_id = s.seller_id;
