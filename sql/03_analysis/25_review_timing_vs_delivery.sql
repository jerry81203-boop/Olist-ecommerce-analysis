-- 25_review_timing_vs_delivery.sql
-- Purpose: Compare when the satisfaction survey was sent and answered with when the order was delivered; 1-star rate by answer timing.
-- Source:  order_data, order_review_data
-- Sample:  delivered orders with delivery dates and a review (N = 95,824)
-- Note:    review_creation_date = date the survey was sent; review_answer_timestamp = when the customer answered.

WITH delivered AS (
    SELECT *
    FROM `Olist_data.order_data`
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
),
reviews AS (
    SELECT
        order_id,
        MIN(review_creation_date) AS first_survey_sent,
        MIN(review_answer_timestamp) AS first_answer,
        MAX(IF(review_score = 1, 1, 0)) AS has_1_star_review
    FROM `Olist_data.order_review_data`
    GROUP BY order_id
)
SELECT
    IF(DATE(d.order_delivered_customer_date) > DATE(d.order_estimated_delivery_date),
       'Late', 'On or before estimate') AS delivery_timing,
    COUNT(*) AS order_count,
    SUM(r.has_1_star_review) AS one_star_orders,
    ROUND(100.0 * COUNTIF(r.first_survey_sent < d.order_delivered_customer_date) / COUNT(*), 1) AS pct_survey_sent_before_delivery,
    ROUND(100.0 * COUNTIF(r.first_answer < d.order_delivered_customer_date) / COUNT(*), 1) AS pct_answered_before_delivery,
    ROUND(100.0 * SUM(IF(r.first_answer < d.order_delivered_customer_date, r.has_1_star_review, 0))
          / SUM(r.has_1_star_review), 1) AS pct_of_one_star_answered_before_delivery,
    ROUND(100.0 * AVG(IF(r.first_answer < d.order_delivered_customer_date, r.has_1_star_review, NULL)), 1) AS one_star_rate_answered_before_pct,
    ROUND(100.0 * AVG(IF(r.first_answer >= d.order_delivered_customer_date, r.has_1_star_review, NULL)), 1) AS one_star_rate_answered_after_pct
FROM delivered AS d
JOIN reviews AS r USING (order_id)
GROUP BY delivery_timing
ORDER BY delivery_timing;

-- (b) Late orders only: 1-star rate by answer timing within each delay group
--     (checks that the before/after gap is not just longer delays being answered earlier)
WITH delivered AS (
    SELECT *
    FROM `Olist_data.order_data`
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
),
reviews AS (
    SELECT
        order_id,
        MIN(review_answer_timestamp) AS first_answer,
        MAX(IF(review_score = 1, 1, 0)) AS has_1_star_review
    FROM `Olist_data.order_review_data`
    GROUP BY order_id
),
late AS (
    SELECT
        DATE_DIFF(DATE(d.order_delivered_customer_date), DATE(d.order_estimated_delivery_date), DAY) AS days_late,
        r.first_answer < d.order_delivered_customer_date AS answered_before_delivery,
        r.has_1_star_review
    FROM delivered AS d
    JOIN reviews AS r USING (order_id)
    WHERE DATE(d.order_delivered_customer_date) > DATE(d.order_estimated_delivery_date)
)
SELECT
    CASE
        WHEN days_late BETWEEN 1 AND 3 THEN '1. 1-3 days late'
        WHEN days_late BETWEEN 4 AND 7 THEN '2. 4-7 days late'
        ELSE '3. 8+ days late'
    END AS delay_group,
    COUNTIF(answered_before_delivery) AS answered_before_n,
    ROUND(100.0 * AVG(IF(answered_before_delivery, has_1_star_review, NULL)), 1) AS one_star_rate_answered_before_pct,
    COUNTIF(NOT answered_before_delivery) AS answered_after_n,
    ROUND(100.0 * AVG(IF(NOT answered_before_delivery, has_1_star_review, NULL)), 1) AS one_star_rate_answered_after_pct
FROM late
GROUP BY delay_group
ORDER BY delay_group;
