USE Olist_Ecommerce;
GO

-- Analyze category translation coverage
SELECT
    COUNT(*) AS Total_Products,

    SUM(CASE
        WHEN p.product_category_name IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Categories,

    SUM(CASE
        WHEN p.product_category_name IS NOT NULL
        AND ct.product_category_name IS NULL
        THEN 1 ELSE 0
    END) AS Untranslated_Products,

    SUM(CASE
        WHEN ct.product_category_name IS NOT NULL
        THEN 1 ELSE 0
    END) AS Translated_Products

FROM dbo.products AS p
LEFT JOIN dbo.category_translation AS ct
    ON p.product_category_name = ct.product_category_name;

    -- Standardize product category names
SELECT TOP 20
    p.product_id,
    p.product_category_name AS Original_Category,

    ct.product_category_name_english
        AS English_Category,

    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS Standardized_Category

FROM dbo.products AS p
LEFT JOIN dbo.category_translation AS ct
    ON p.product_category_name = ct.product_category_name;