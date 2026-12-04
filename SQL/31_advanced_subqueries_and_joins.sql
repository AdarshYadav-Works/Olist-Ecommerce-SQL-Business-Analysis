USE Olist_Ecommerce;
GO

-- Business Question 18:
-- Identify above-average performing products

WITH Product_Sales AS
(
    SELECT
        oi.product_id,
        COUNT(*) AS Items_Sold,
        SUM(oi.price) AS Total_GMV

    FROM dbo.order_items AS oi

    INNER JOIN dbo.orders AS o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY oi.product_id
)

SELECT TOP 15
    ps.product_id,
    ps.Items_Sold,

    CAST(ps.Total_GMV AS DECIMAL(18,2))
        AS Product_GMV,

    CAST(
        (SELECT AVG(Total_GMV) FROM Product_Sales)
        AS DECIMAL(18,2)
    ) AS Average_Product_GMV,

    CAST(
        ps.Total_GMV -
        (SELECT AVG(Total_GMV) FROM Product_Sales)
        AS DECIMAL(18,2)
    ) AS Above_Average_Value

FROM Product_Sales AS ps

WHERE ps.Total_GMV >
    (SELECT AVG(Total_GMV) FROM Product_Sales)

ORDER BY ps.Total_GMV DESC, ps.product_id;

-- Business Question 19:
-- Identify active and inactive sellers using RIGHT JOIN

WITH Seller_Sales AS
(
    SELECT
        oi.seller_id,

        COUNT(DISTINCT oi.order_id)
            AS Delivered_Orders,

        SUM(oi.price) AS Total_GMV

    FROM dbo.order_items AS oi

    INNER JOIN dbo.orders AS o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY oi.seller_id
),

Seller_Activity AS
(
    SELECT
        s.seller_id,

        COALESCE(ss.Delivered_Orders, 0)
            AS Delivered_Orders,

        COALESCE(ss.Total_GMV, 0)
            AS Total_GMV,

        CASE
            WHEN ss.seller_id IS NULL
                THEN 'Inactive Seller'
            ELSE 'Active Seller'
        END AS Seller_Status

    FROM Seller_Sales AS ss

    RIGHT JOIN dbo.sellers AS s
        ON ss.seller_id = s.seller_id
)

SELECT
    Seller_Status,

    COUNT(*) AS Total_Sellers,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Seller_Percentage,

    CAST(SUM(Total_GMV) AS DECIMAL(18,2))
        AS Total_GMV

FROM Seller_Activity

GROUP BY Seller_Status

ORDER BY Total_Sellers DESC;