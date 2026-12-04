-- Validate category translations after cleaning
SELECT
    COUNT(*) AS Total_Translations,
    COUNT(DISTINCT product_category_name)
        AS Unique_Portuguese_Categories,
    COUNT(DISTINCT product_category_name_english)
        AS Unique_English_Categories,
    SUM(CASE
        WHEN product_category_name = 'product_category_name'
        THEN 1 ELSE 0
    END) AS Header_Rows
FROM dbo.category_translation;