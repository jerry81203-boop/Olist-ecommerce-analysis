-- 04_delivery_stats_descriptive.sql
-- Purpose: Descriptive statistics (mean, SD, quartiles, P95) for price, freight, payment, delivery days and delay days.
-- Source:  order_data, order_items_data, order_payments_data

WITH delivery_metrics AS (
    SELECT
        DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_purchase_timestamp), DAY) AS delivery_days,
        DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_estimated_delivery_date), DAY) AS delay_days
    FROM `Olist_data.order_data`
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)

SELECT
    'item_price (BRL)' AS metric,
    COUNT(price) AS n,
    ROUND(AVG(price), 2) AS mean,
    ROUND(STDDEV(price), 2) AS sd,
    ROUND(MIN(price), 2) AS min_val,
    ROUND(APPROX_QUANTILES(price, 100)[OFFSET(25)], 2) AS q1,
    ROUND(APPROX_QUANTILES(price, 100)[OFFSET(50)], 2) AS median,
    ROUND(APPROX_QUANTILES(price, 100)[OFFSET(75)], 2) AS q3,
    ROUND(APPROX_QUANTILES(price, 100)[OFFSET(95)], 2) AS p95,
    ROUND(MAX(price), 2) AS max_val
FROM `Olist_data.order_items_data`

UNION ALL

SELECT
    'freight_value (BRL)' AS metric,
    COUNT(freight_value),
    ROUND(AVG(freight_value), 2),
    ROUND(STDDEV(freight_value), 2),
    ROUND(MIN(freight_value), 2),
    ROUND(APPROX_QUANTILES(freight_value, 100)[OFFSET(25)], 2),
    ROUND(APPROX_QUANTILES(freight_value, 100)[OFFSET(50)], 2),
    ROUND(APPROX_QUANTILES(freight_value, 100)[OFFSET(75)], 2),
    ROUND(APPROX_QUANTILES(freight_value, 100)[OFFSET(95)], 2),
    ROUND(MAX(freight_value), 2)
FROM `Olist_data.order_items_data`

UNION ALL

SELECT
    'payment_value (BRL)' AS metric,
    COUNT(payment_value),
    ROUND(AVG(payment_value), 2),
    ROUND(STDDEV(payment_value), 2),
    ROUND(MIN(payment_value), 2),
    ROUND(APPROX_QUANTILES(payment_value, 100)[OFFSET(25)], 2),
    ROUND(APPROX_QUANTILES(payment_value, 100)[OFFSET(50)], 2),
    ROUND(APPROX_QUANTILES(payment_value, 100)[OFFSET(75)], 2),
    ROUND(APPROX_QUANTILES(payment_value, 100)[OFFSET(95)], 2),
    ROUND(MAX(payment_value), 2)
FROM `Olist_data.order_payments_data`

UNION ALL

SELECT
    'payment_installments' AS metric,
    COUNT(payment_installments),
    ROUND(AVG(payment_installments), 2),
    ROUND(STDDEV(payment_installments), 2),
    MIN(payment_installments),
    APPROX_QUANTILES(payment_installments, 100)[OFFSET(25)],
    APPROX_QUANTILES(payment_installments, 100)[OFFSET(50)],
    APPROX_QUANTILES(payment_installments, 100)[OFFSET(75)],
    APPROX_QUANTILES(payment_installments, 100)[OFFSET(95)],
    MAX(payment_installments)
FROM `Olist_data.order_payments_data`

UNION ALL

SELECT
    'review_score (1-5)' AS metric,
    COUNT(review_score),
    ROUND(AVG(review_score), 2),
    ROUND(STDDEV(review_score), 2),
    MIN(review_score),
    APPROX_QUANTILES(review_score, 100)[OFFSET(25)],
    APPROX_QUANTILES(review_score, 100)[OFFSET(50)],
    APPROX_QUANTILES(review_score, 100)[OFFSET(75)],
    APPROX_QUANTILES(review_score, 100)[OFFSET(95)],
    MAX(review_score)
FROM `Olist_data.order_review_data`

UNION ALL

SELECT
    'delivery_days' AS metric,
    COUNT(delivery_days),
    ROUND(AVG(delivery_days), 2),
    ROUND(STDDEV(delivery_days), 2),
    MIN(delivery_days),
    APPROX_QUANTILES(delivery_days, 100)[OFFSET(25)],
    APPROX_QUANTILES(delivery_days, 100)[OFFSET(50)],
    APPROX_QUANTILES(delivery_days, 100)[OFFSET(75)],
    APPROX_QUANTILES(delivery_days, 100)[OFFSET(95)],
    MAX(delivery_days)
FROM delivery_metrics

UNION ALL

SELECT
    'delay_days (+ = late)' AS metric,
    COUNT(delay_days),
    ROUND(AVG(delay_days), 2),
    ROUND(STDDEV(delay_days), 2),
    MIN(delay_days),
    APPROX_QUANTILES(delay_days, 100)[OFFSET(25)],
    APPROX_QUANTILES(delay_days, 100)[OFFSET(50)],
    APPROX_QUANTILES(delay_days, 100)[OFFSET(75)],
    APPROX_QUANTILES(delay_days, 100)[OFFSET(95)],
    MAX(delay_days)
FROM delivery_metrics;
