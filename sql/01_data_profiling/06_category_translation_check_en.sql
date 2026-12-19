-- 06_category_translation_check_en.sql
-- Purpose: Inspect the English category names in the translation table (loaded without a header row).
-- Source:  category_name_translation

SELECT string_field_1 FROM `Olist_data.category_name_translation` LIMIT 1000
