-- 24_basket_type_risk.sql
-- Purpose: Split multi-item orders into same-product multi-unit, multi-product single-seller and multi-seller baskets; compare 1-star and late rates.
-- Source:  order_items_data, vw_olist_order_mart
-- Sample:  delivered orders with delivery dates and a review (N = 95,824)

WITH basket AS (
    SELECT
        order_id,
        COUNT(*) AS units,
        COUNT(DISTINCT product_id) AS products,
        COUNT(DISTINCT seller_id) AS sellers
    FROM `Olist_data.order_items_data`
    GROUP BY order_id
)
SELECT
    CASE
        WHEN b.units = 1 THEN '1. Single item'
        WHEN b.sellers > 1 THEN '4. Multiple sellers'
        WHEN b.products > 1 THEN '3. Multiple products, one seller'
        ELSE '2. Same product, multiple units'
    END AS basket_type,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    ROUND(100.0 * AVG(m.has_1_star_review), 2) AS one_star_rate_pct,
    ROUND(100.0 * AVG(IF(m.delay_days > 0, 1, 0)), 2) AS late_rate_pct,
    ROUND(100.0 * AVG(IF(m.delay_days <= 0, m.has_1_star_review, NULL)), 2) AS one_star_rate_on_time_pct
FROM `Olist_data.vw_olist_order_mart` AS m
JOIN basket AS b USING (order_id)
WHERE m.order_status = 'delivered'
  AND m.delay_days IS NOT NULL
  AND m.avg_review_score IS NOT NULL
GROUP BY basket_type
ORDER BY basket_type;
