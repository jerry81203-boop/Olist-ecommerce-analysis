-- 22_order_level_tableau_extract.sql
-- Purpose: Order-level extract feeding the Tableau dashboard (delay bucket, installment tier, 1-star flag).
-- Source:  vw_olist_order_mart

SELECT
    order_id,
    customer_state,
    shipping_scope,
    primary_payment_type,
    gmv_total,
    has_1_star_review,
    IF(delay_days > 0, 1, 0) AS is_late,
    CASE
        WHEN delay_days < 0 THEN '1. Early'
        WHEN delay_days = 0 THEN '2. On-Time'
        WHEN delay_days BETWEEN 1 AND 3 THEN '3. 1-3 Days Late'
        WHEN delay_days BETWEEN 4 AND 7 THEN '4. 4-7 Days Late'
        ELSE '5. 8+ Days Late'
    END AS delay_bucket,
    CASE
        WHEN primary_payment_type != 'credit_card' OR max_installments IS NULL THEN 'Non-CC'
        WHEN max_installments <= 1 THEN '1x (Full)'
        WHEN max_installments BETWEEN 2 AND 3 THEN '2-3x'
        WHEN max_installments BETWEEN 4 AND 6 THEN '4-6x'
        WHEN max_installments BETWEEN 7 AND 10 THEN '7-10x'
        ELSE '11+x'
    END AS installment_tier
FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND delay_days IS NOT NULL
  AND avg_review_score IS NOT NULL
  AND gmv_total > 0;
