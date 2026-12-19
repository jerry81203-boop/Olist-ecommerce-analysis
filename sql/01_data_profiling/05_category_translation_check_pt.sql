-- 05_category_translation_check_pt.sql
-- Purpose: Inspect the Portuguese category names in the translation table (loaded without a header row).
-- Source:  category_name_translation

SELECT string_field_0 FROM `Olist_data.category_name_translation` LIMIT 1000
