USE Olist_Ecommerce;
GO

-- 1. Identify geographical anomalies
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN geolocation_lat BETWEEN -34 AND 6
        AND geolocation_lng BETWEEN -74 AND -28
        THEN 1 ELSE 0
    END) AS Within_Boundaries,
    SUM(CASE
        WHEN geolocation_lat NOT BETWEEN -34 AND 6
        OR geolocation_lng NOT BETWEEN -74 AND -28
        THEN 1 ELSE 0
    END) AS Outside_Boundaries
FROM dbo.geolocation;
GO

-- 2. Create cleaned geolocation table
-- Skip creation if the table already exists

IF OBJECT_ID('dbo.geolocation_clean', 'U') IS NULL
BEGIN
    ;WITH Clean_Geolocation AS
    (
        SELECT DISTINCT
            geolocation_zip_code_prefix,
            geolocation_lat,
            geolocation_lng,
            geolocation_city,
            geolocation_state
        FROM dbo.geolocation
        WHERE geolocation_lat BETWEEN -34 AND 6
          AND geolocation_lng BETWEEN -74 AND -28
    )
    SELECT
        geolocation_zip_code_prefix AS zip_code_prefix,
        AVG(geolocation_lat) AS latitude,
        AVG(geolocation_lng) AS longitude,
        COUNT(*) AS Location_Observations
    INTO dbo.geolocation_clean
    FROM Clean_Geolocation
    GROUP BY geolocation_zip_code_prefix;
END;
GO

-- 3. Preview cleaned records
SELECT TOP 10 *
FROM dbo.geolocation_clean;

-- 4. Validate cleaned data
SELECT
    COUNT(*) AS Total_Clean_Records,
    COUNT(DISTINCT zip_code_prefix) AS Unique_Zip_Codes,
    COUNT(*) - COUNT(DISTINCT zip_code_prefix)
        AS Duplicate_Zip_Codes
FROM dbo.geolocation_clean;

-- 5. Confirm original data is preserved
SELECT COUNT(*) AS Original_Records
FROM dbo.geolocation;