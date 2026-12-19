-- cc_category_gmv_top10
-- 最近一次執行：2026-12-15 11:34（台北時間）
-- 已儲存查詢：(Classic) 2026-12-19 14:59:52
-- 備註：原儲存名稱是時間戳，檔名依內容命名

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
