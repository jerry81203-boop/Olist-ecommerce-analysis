-- 18_for_regression.sql
-- Purpose: Order-level feature set for the binomial logistic regression on 1-star reviews (run in jamovi).
-- Source:  vw_olist_order_mart

SELECT
    order_id,

    -- Dependent variable Y (0 = not 1-star, 1 = 1-star review)
    has_1_star_review,

    -- Key predictor: delivery delay
    IF(delay_days > 0, 1, 0) AS is_late,
    GREATEST(delay_days, 0) AS days_late,                -- Days late only; early deliveries set to 0

    -- Key predictor: freight burden
    ROUND(freight_ratio * 10, 2) AS freight_ratio_10pct, -- 1 unit = +10 pp freight ratio
    IF(freight_ratio >= 0.30, 1, 0) AS is_high_freight,  -- High freight-ratio flag (>= 30%)

    -- Control variables
    IF(shipping_scope = 'Cross State', 1, 0) AS is_cross_state,
    IF(customer_state = 'RJ', 1, 0) AS is_rj,
    IF(item_count > 1, 1, 0) AS is_multi_item,
    ROUND(LN(gmv_total), 3) AS log_gmv                   -- Natural log to correct right skew

FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND delay_days IS NOT NULL
  AND avg_review_score IS NOT NULL
  AND freight_ratio IS NOT NULL
  AND gmv_total > 0
  AND shipping_scope IN ('Same State', 'Cross State');
