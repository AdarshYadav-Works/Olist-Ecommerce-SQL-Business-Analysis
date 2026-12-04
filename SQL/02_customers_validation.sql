USE Olist_Ecommerce;
GO

-- Preview customer records
SELECT TOP 10 *
FROM dbo.customers;

-- Validate total records and unique customers
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT customer_unique_id) AS Unique_Customers
FROM dbo.customers;