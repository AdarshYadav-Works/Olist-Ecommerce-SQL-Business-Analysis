USE Olist_Ecommerce;
GO

-- Preview geolocation records
SELECT TOP 10 *
FROM dbo.geolocation;

-- Validate geolocation records
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT geolocation_zip_code_prefix) 
        AS Unique_Zip_Codes,
    COUNT(DISTINCT geolocation_city) AS Unique_Cities,
    COUNT(DISTINCT geolocation_state) AS Unique_States
FROM dbo.geolocation;

-- Check geographical coordinate ranges
SELECT
    MIN(geolocation_lat) AS Minimum_Latitude,
    MAX(geolocation_lat) AS Maximum_Latitude,
    MIN(geolocation_lng) AS Minimum_Longitude,
    MAX(geolocation_lng) AS Maximum_Longitude
FROM dbo.geolocation;

-- Identify duplicate records
SELECT
    COUNT(*) - COUNT(DISTINCT CONCAT(
        geolocation_zip_code_prefix, '|',
        CONVERT(varchar(30), geolocation_lat, 3), '|',
        CONVERT(varchar(30), geolocation_lng, 3), '|',
        geolocation_city, '|',
        geolocation_state
    )) AS Duplicate_Records
FROM dbo.geolocation;