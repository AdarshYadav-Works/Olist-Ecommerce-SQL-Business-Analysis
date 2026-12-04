USE Olist_Ecommerce;
GO

-- Validate order records and missing dates
SELECT
    COUNT(*) AS Total_Orders,
    COUNT(DISTINCT order_id) AS Unique_Orders,
    COUNT(*) - COUNT(order_approved_at) AS Missing_Approval,
    COUNT(*) - COUNT(order_delivered_carrier_date) AS Missing_Dispatch,
    COUNT(*) - COUNT(order_delivered_customer_date) AS Missing_Delivery
FROM dbo.orders;