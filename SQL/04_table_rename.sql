USE Olist_Ecommerce;
GO

-- Rename the imported Orders table
-- Check whether renaming is required

IF OBJECT_ID('dbo.olist_orders_dataset', 'U') IS NOT NULL
   AND OBJECT_ID('dbo.orders', 'U') IS NULL
BEGIN
    EXEC sp_rename
        'dbo.olist_orders_dataset',
        'orders',
        'OBJECT';

    PRINT 'Orders table renamed successfully.';
END
ELSE
BEGIN
    PRINT 'Renaming not required. Check existing table names.';
END;
GO

-- Verify the table name
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
AND TABLE_NAME = 'orders';