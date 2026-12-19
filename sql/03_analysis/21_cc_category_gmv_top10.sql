-- 21_cc_category_gmv_top10.sql
-- Purpose: Top 10 categories by credit-card GMV, with AOV and share of 6+ installment orders.
-- Source:  vw_olist_order_mart

SELECT
    primary_category,
    COUNT(*) AS cc_order_count,
    ROUND(SUM(gmv_total), 2) AS cc_total_gmv,
    ROUND(AVG(gmv_total), 2) AS aov,
    ROUND(AVG(max_installments), 2) AS avg_installments,
    ROUND(100.0 * AVG(IF(max_installments >= 6, 1, 0)), 2) AS pct_6plus_installments
FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND primary_payment_type = 'credit_card'
  AND primary_category != 'unknown'
  AND max_installments IS NOT NULL
GROUP BY primary_category
ORDER BY cc_total_gmv DESC
LIMIT 10;
