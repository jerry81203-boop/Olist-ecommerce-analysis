-- 01_customer_descriptive.sql
-- Purpose: Profile order and customer counts; estimate the repeat-order rate using customer_unique_id.
-- Source:  order_data, customers_dataset

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    COUNT(DISTINCT o.customer_id) AS unique_order_customer_ids,
    COUNT(DISTINCT c.customer_unique_id) AS unique_real_customers,
    ROUND(100.0 * (1 - COUNT(DISTINCT c.customer_unique_id) / COUNT(DISTINCT o.order_id)), 2) AS repeat_order_rate_pct
FROM `Olist_data.order_data` AS o
LEFT JOIN `Olist_data.customers_dataset` AS c
    ON o.customer_id = c.customer_id;
