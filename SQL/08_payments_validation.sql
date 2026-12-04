USE Olist_Ecommerce;
GO

-- Preview payment records
SELECT TOP 10 *
FROM dbo.payments;

-- Validate payment records
SELECT
    COUNT(*) AS Total_Payments,
    COUNT(DISTINCT order_id) AS Unique_Orders,
    COUNT(DISTINCT payment_type) AS Payment_Types,
    CAST(SUM(payment_value) AS DECIMAL(18,2))
        AS Total_Payment_Value
FROM dbo.payments;

-- Analyze payment methods
SELECT
    payment_type,
    COUNT(*) AS Payment_Count,
    CAST(SUM(payment_value) AS DECIMAL(18,2))
        AS Total_Amount,
    CAST(AVG(payment_value) AS DECIMAL(18,2))
        AS Average_Payment
FROM dbo.payments
GROUP BY payment_type
ORDER BY Total_Amount DESC;

-- Check duplicate composite keys
SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS Duplicate_Count
FROM dbo.payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;