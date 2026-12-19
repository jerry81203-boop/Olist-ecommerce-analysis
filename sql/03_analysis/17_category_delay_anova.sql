-- 17_category_delay_anova.sql
-- Purpose: Order-level extract of the 12 largest categories for Welch's ANOVA on delay days (run in jamovi).
-- Source:  vw_olist_order_mart

WITH top_categories AS (
    SELECT primary_category
    FROM `Olist_data.vw_olist_order_mart`
    WHERE order_status = 'delivered'
      AND delay_days IS NOT NULL
      AND primary_category != 'unknown'
    GROUP BY primary_category
    ORDER BY COUNT(*) DESC
    LIMIT 12
)
SELECT
    m.order_id,
    m.primary_category,
    m.shipping_scope,
    m.delay_days,
    IF(m.delay_days > 0, 1, 0) AS is_late
FROM `Olist_data.vw_olist_order_mart` AS m
INNER JOIN top_categories AS tc
    USING (primary_category)
WHERE m.order_status = 'delivered'
  AND m.delay_days IS NOT NULL
  AND m.shipping_scope IN ('Same State', 'Cross State');
