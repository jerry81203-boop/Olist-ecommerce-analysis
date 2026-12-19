-- 10_vw_stg_orders_logistics.sql
-- Purpose: Staging view: delivery timeline metrics (seller handling, carrier transit, delay vs. estimate) and delay buckets.
-- Source:  order_data

CREATE OR REPLACE VIEW `Olist_data.vw_stg_orders_logistics` AS
WITH base_dates AS (
    SELECT
        order_id,
        customer_id,
        order_status,
        DATE(order_purchase_timestamp) AS purchase_date,
        FORMAT_DATE('%Y-%m', DATE(order_purchase_timestamp)) AS purchase_month,
        DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_purchase_timestamp), DAY) AS delivery_days,
        DATE_DIFF(DATE(order_delivered_carrier_date), DATE(order_purchase_timestamp), DAY) AS seller_handling_days,
        DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_delivered_carrier_date), DAY) AS carrier_transit_days,
        DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_estimated_delivery_date), DAY) AS delay_days
    FROM `Olist_data.order_data`
)
SELECT
    *,
    CASE
        WHEN order_status != 'delivered' OR delay_days IS NULL THEN 'Not Delivered'
        WHEN delay_days < 0 THEN 'Early'
        WHEN delay_days = 0 THEN 'On Time'
        WHEN delay_days BETWEEN 1 AND 3 THEN 'Late 1-3 Days'
        WHEN delay_days BETWEEN 4 AND 7 THEN 'Late 4-7 Days'
        ELSE 'Late 8+ Days'
    END AS delay_bucket
FROM base_dates;
