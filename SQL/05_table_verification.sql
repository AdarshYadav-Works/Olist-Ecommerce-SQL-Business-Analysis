USE Olist_Ecommerce;
GO

SELECT
    SCHEMA_NAME(schema_id) AS Schema_Name,
    name AS Table_Name
FROM sys.tables
ORDER BY name;