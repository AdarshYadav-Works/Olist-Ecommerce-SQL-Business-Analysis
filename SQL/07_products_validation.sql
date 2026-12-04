USE Olist_Ecommerce;
GO

-- Preview product records
SELECT TOP 10 *
FROM dbo.products;

-- Validate product records and categories
SELECT
    COUNT(*) AS Total_Products,
    COUNT(DISTINCT product_id) AS Unique_Products,
    COUNT(DISTINCT product_category_name) AS Unique_Categories,
    COUNT(*) - COUNT(product_category_name) AS Missing_Categories
FROM dbo.products;

-- Check missing product attributes
SELECT
    COUNT(*) - COUNT(product_name_lenght) AS Missing_Name_Length,
    COUNT(*) - COUNT(product_description_lenght) AS Missing_Description,
    COUNT(*) - COUNT(product_photos_qty) AS Missing_Photos,
    COUNT(*) - COUNT(product_weight_g) AS Missing_Weight,
    COUNT(*) - COUNT(product_length_cm) AS Missing_Length,
    COUNT(*) - COUNT(product_height_cm) AS Missing_Height,
    COUNT(*) - COUNT(product_width_cm) AS Missing_Width
FROM dbo.products;