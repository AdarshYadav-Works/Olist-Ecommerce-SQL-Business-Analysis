USE Olist_Ecommerce;
GO

-- Preview seller records
SELECT TOP 10 *
FROM dbo.sellers;

-- Validate seller records
SELECT
    COUNT(*) AS Total_Sellers,
    COUNT(DISTINCT seller_id) AS Unique_Sellers,
    COUNT(DISTINCT seller_city) AS Unique_Cities,
    COUNT(DISTINCT seller_state) AS Unique_States
FROM dbo.sellers;

-- Analyze geographical distribution of sellers
SELECT
    seller_state,
    COUNT(*) AS Seller_Count
FROM dbo.sellers
GROUP BY seller_state
ORDER BY Seller_Count DESC;