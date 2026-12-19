-- 09_vw_stg_order_reviews.sql
-- Purpose: Staging view: aggregate reviews to one row per order (average score, 1-star flag).
-- Source:  order_review_data

CREATE OR REPLACE VIEW `Olist_data.vw_stg_order_reviews` AS
SELECT
    order_id,
    COUNT(DISTINCT review_id) AS review_count,
    ROUND(AVG(review_score), 2) AS avg_review_score,
    MAX(CASE WHEN review_score = 1 THEN 1 ELSE 0 END) AS has_1_star_review
FROM `Olist_data.order_review_data`
GROUP BY order_id;
