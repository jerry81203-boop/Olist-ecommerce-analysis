-- for_regression
-- 最近一次執行：2026-12-15 10:55（台北時間）
-- 已儲存查詢：(Classic) FOR_regression

SELECT 
order_id,

    -- 依變數 Y (0 = 非 1 星, 1 = 1 星負評)
    has_1_star_review,

    -- 核心自變數：物流延遲
    IF(delay_days > 0, 1, 0) AS is_late,
    GREATEST(delay_days, 0) AS days_late,                -- 僅保留遲到天數，提早送達歸 0

    -- 核心自變數：運費負擔
    ROUND(freight_ratio * 10, 2) AS freight_ratio_10pct, -- 每單位 = 運費佔比增加 10%
    IF(freight_ratio >= 0.30, 1, 0) AS is_high_freight,  -- 高運費佔比旗標 (>=30%)

    -- 控制變項
    IF(shipping_scope = 'Cross State', 1, 0) AS is_cross_state,
    IF(customer_state = 'RJ', 1, 0) AS is_rj,
    IF(item_count > 1, 1, 0) AS is_multi_item,
    ROUND(LN(gmv_total), 3) AS log_gmv                   -- 自然對數修正右偏分佈

FROM `Olist_data.vw_olist_order_mart`
WHERE order_status = 'delivered'
  AND delay_days IS NOT NULL
  AND avg_review_score IS NOT NULL
  AND freight_ratio IS NOT NULL
  AND gmv_total > 0
  AND shipping_scope IN ('Same State', 'Cross State');
