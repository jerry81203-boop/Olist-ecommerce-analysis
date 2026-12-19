-- 20_instalment_rates.sql
-- Purpose: Credit-card orders by installment tier: order share, GMV share (within credit-card orders), AOV and 1-star rate.
-- Source:  vw_olist_order_mart

WITH cc_orders AS (
    SELECT
        order_id,
        gmv_total,
        max_installments,
        avg_review_score,
        has_1_star_review,
        CASE
            WHEN max_installments <= 1 THEN '1x (Full Payment)'
            WHEN max_installments BETWEEN 2 AND 3 THEN '2-3x'
            WHEN max_installments BETWEEN 4 AND 6 THEN '4-6x'
            WHEN max_installments BETWEEN 7 AND 10 THEN '7-10x'
            ELSE '11+x'
        END AS installment_tier
    FROM `Olist_data.vw_olist_order_mart`
    WHERE order_status = 'delivered'
      AND primary_payment_type = 'credit_card'
      AND max_installments IS NOT NULL
      AND gmv_total IS NOT NULL
)
SELECT
    installment_tier,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS order_share_pct,
    ROUND(SUM(gmv_total), 2) AS total_gmv,
    ROUND(100.0 * SUM(gmv_total) / SUM(SUM(gmv_total)) OVER (), 2) AS gmv_share_pct,
    ROUND(AVG(gmv_total), 2) AS aov,
    ROUND(APPROX_QUANTILES(gmv_total, 100)[OFFSET(50)], 2) AS median_order_value,
    ROUND(AVG(avg_review_score), 2) AS mean_review_score,
    ROUND(100.0 * AVG(has_1_star_review), 2) AS one_star_rate_pct
FROM cc_orders
GROUP BY installment_tier
ORDER BY
    CASE installment_tier
        WHEN '1x (Full Payment)' THEN 1
        WHEN '2-3x' THEN 2
        WHEN '4-6x' THEN 3
        WHEN '7-10x' THEN 4
        ELSE 5
    END;
