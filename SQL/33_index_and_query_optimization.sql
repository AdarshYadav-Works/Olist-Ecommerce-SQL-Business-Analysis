USE Olist_Ecommerce;
GO

-- Examine existing database indexes

SELECT
    OBJECT_NAME(i.object_id) AS Table_Name,
    i.name AS Index_Name,
    i.type_desc AS Index_Type,
    i.is_primary_key AS Is_Primary_Key,
    i.is_unique AS Is_Unique

FROM sys.indexes AS i

WHERE i.object_id IN
(
    SELECT object_id
    FROM sys.tables
)

AND i.index_id > 0

ORDER BY Table_Name, Index_Name;

-- Baseline performance before optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    COUNT(*) AS Delivered_Orders

FROM dbo.orders

WHERE order_status = 'delivered'
AND order_purchase_timestamp >= '2018-05-01'
AND order_purchase_timestamp < '2018-06-01';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- Create a composite non-clustered index
-- Optimize order status and date-range filtering

CREATE NONCLUSTERED INDEX IX_Orders_Status_PurchaseDate
ON dbo.orders
(
    order_status,
    order_purchase_timestamp
);
GO

-- Verify the newly created index
SELECT
    name AS Index_Name,
    type_desc AS Index_Type,
    is_primary_key AS Is_Primary_Key,
    is_unique AS Is_Unique
FROM sys.indexes
WHERE object_id = OBJECT_ID(N'dbo.orders')
    AND index_id > 0;

-- Performance after index optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    COUNT(*) AS Delivered_Orders
FROM dbo.orders
WHERE order_status = 'delivered'
AND order_purchase_timestamp >= '2018-05-01'
AND order_purchase_timestamp < '2018-06-01';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;