USE Olist_Ecommerce;
GO

-- Preview order item records
SELECT TOP 10 *
FROM dbo.order_items;

-- Validate imported records
SELECT
    COUNT(*) AS Total_Order_Items,
    COUNT(DISTINCT order_id) AS Unique_Orders,
    COUNT(DISTINCT product_id) AS Unique_Products,
    COUNT(DISTINCT seller_id) AS Unique_Sellers
FROM dbo.order_items;

-- Check for duplicate composite keys
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS Duplicate_Count
FROM dbo.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;