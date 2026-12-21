-- 26_one_star_review_keywords.sql
-- Purpose: Classify 1-star review comments (Portuguese, accents removed) with keyword rules and compare complaint types by delivery timing and basket type.
-- Source:  order_review_data, order_items_data, vw_olist_order_mart
-- Sample:  1-star reviews with a comment on delivered orders with delivery dates
-- Keyword guide: falt = missing, so veio um = only one arrived, nao recebi = not received,
--                errado = wrong, quebrado = broken, defeito = defect, pessimo = terrible.
-- Note:    a comment can match several categories.
-- Validation (manual reading of the 25-comment samples from (b), Dec 2026):
--   damaged_or_defective          25/25 relevant (100%)
--   missing_items                 22/25 relevant (88%)
--   not_received                  18/25 nothing received, 5/25 part of the order missing, 2/25 unrelated
--   wrong_item                    17/25 relevant (68%)  -> noisy ("outro produto", "nota fiscal errada")
--   quality_or_generic_negative   14/25 product quality, 3/25 generic negative (68%) -> noisy
--   Recall check: 15 of 30 on-time multi-item comments NOT flagged as missing_items still describe a
--   partial delivery (e.g. "recebi apenas 01"), so pct_missing_items is a conservative lower bound.

-- (a) Share of 1-star comments mentioning each complaint type
WITH basket AS (
    SELECT order_id, COUNT(*) AS units, COUNT(DISTINCT seller_id) AS sellers
    FROM `Olist_data.order_items_data`
    GROUP BY order_id
),
comments AS (
    SELECT
        order_id,
        LOWER(REGEXP_REPLACE(NORMALIZE(review_comment_message, NFD), r'\pM', '')) AS msg
    FROM `Olist_data.order_review_data`
    WHERE review_score = 1
      AND review_comment_message IS NOT NULL
      AND TRIM(review_comment_message) != ''
)
SELECT
    CASE
        WHEN m.delay_days > 0 THEN '1. Late'
        WHEN b.sellers > 1 THEN '2. On time - multiple sellers'
        WHEN b.units > 1 THEN '3. On time - multiple units, one seller'
        ELSE '4. On time - single item'
    END AS order_group,
    COUNT(*) AS one_star_comments,
    ROUND(100.0 * AVG(IF(REGEXP_CONTAINS(c.msg, r'falt|incomplet|metade|(so|apenas|somente) (veio|recebi|chegou|um|uma|1)|nao (veio|vieram) (o|a|os|as|todos|todas)'), 1, 0)), 1) AS pct_missing_items,
    ROUND(100.0 * AVG(IF(REGEXP_CONTAINS(c.msg, r'nao (recebi|chegou|foi entregue)|ainda nao|aguardando'), 1, 0)), 1) AS pct_not_received,
    ROUND(100.0 * AVG(IF(REGEXP_CONTAINS(c.msg, r'errad|diferente|outro produto'), 1, 0)), 1) AS pct_wrong_item,
    ROUND(100.0 * AVG(IF(REGEXP_CONTAINS(c.msg, r'quebrad|danificad|amassad|defeit|nao funciona'), 1, 0)), 1) AS pct_damaged_or_defective,
    ROUND(100.0 * AVG(IF(REGEXP_CONTAINS(c.msg, r'qualidade|pessim|ruim|horrivel'), 1, 0)), 1) AS pct_quality_or_generic_negative
FROM comments AS c
JOIN basket AS b USING (order_id)
JOIN `Olist_data.vw_olist_order_mart` AS m USING (order_id)
WHERE m.order_status = 'delivered'
  AND m.delay_days IS NOT NULL
GROUP BY order_group
ORDER BY order_group;

-- (b) Validation sample: 25 matched comments per category (precision) and
--     30 unmatched on-time multi-item comments (recall check for missing items).
--     FARM_FINGERPRINT gives the same "random" sample every run.
WITH basket AS (
    SELECT order_id, COUNT(*) AS units
    FROM `Olist_data.order_items_data`
    GROUP BY order_id
),
comments AS (
    SELECT
        r.review_id,
        r.order_id,
        r.review_comment_message AS comment,
        LOWER(REGEXP_REPLACE(NORMALIZE(r.review_comment_message, NFD), r'\pM', '')) AS msg,
        b.units,
        m.delay_days
    FROM `Olist_data.order_review_data` AS r
    JOIN basket AS b USING (order_id)
    JOIN `Olist_data.vw_olist_order_mart` AS m USING (order_id)
    WHERE r.review_score = 1
      AND r.review_comment_message IS NOT NULL
      AND TRIM(r.review_comment_message) != ''
      AND m.order_status = 'delivered'
      AND m.delay_days IS NOT NULL
),
flagged AS (
    SELECT
        *,
        REGEXP_CONTAINS(msg, r'falt|incomplet|metade|(so|apenas|somente) (veio|recebi|chegou|um|uma|1)|nao (veio|vieram) (o|a|os|as|todos|todas)') AS missing_items,
        REGEXP_CONTAINS(msg, r'nao (recebi|chegou|foi entregue)|ainda nao|aguardando') AS not_received,
        REGEXP_CONTAINS(msg, r'errad|diferente|outro produto') AS wrong_item,
        REGEXP_CONTAINS(msg, r'quebrad|danificad|amassad|defeit|nao funciona') AS damaged_or_defective,
        REGEXP_CONTAINS(msg, r'qualidade|pessim|ruim|horrivel') AS quality_or_generic_negative
    FROM comments
),
samples AS (
    SELECT 'missing_items' AS check_type, review_id, comment FROM flagged WHERE missing_items
    UNION ALL SELECT 'not_received', review_id, comment FROM flagged WHERE not_received
    UNION ALL SELECT 'wrong_item', review_id, comment FROM flagged WHERE wrong_item
    UNION ALL SELECT 'damaged_or_defective', review_id, comment FROM flagged WHERE damaged_or_defective
    UNION ALL SELECT 'quality_or_generic_negative', review_id, comment FROM flagged WHERE quality_or_generic_negative
    UNION ALL SELECT 'recall_unmatched_multi_item_on_time', review_id, comment FROM flagged
        WHERE units > 1 AND delay_days <= 0 AND NOT missing_items
)
SELECT check_type, review_id, comment
FROM samples
QUALIFY ROW_NUMBER() OVER (PARTITION BY check_type ORDER BY FARM_FINGERPRINT(review_id))
        <= IF(check_type LIKE 'recall%', 30, 25)
ORDER BY check_type, review_id;
