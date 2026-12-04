USE Olist_Ecommerce;
GO

-- Business Question 8:
-- Which sellers contribute the most to marketplace sales?

WITH Seller_Performance AS
(
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,

        COUNT(DISTINCT oi.order_id)
            AS Total_Orders,

        COUNT(DISTINCT oi.product_id)
            AS Unique_Products,

        COUNT(*) AS Items_Sold,

        SUM(oi.price) AS Total_GMV,

        SUM(oi.freight_value) AS Total_Freight,

        AVG(oi.price) AS Average_Item_Price

    FROM dbo.sellers AS s

    INNER JOIN dbo.order_items AS oi
        ON s.seller_id = oi.seller_id

    INNER JOIN dbo.orders AS o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        s.seller_id,
        s.seller_city,
        s.seller_state
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY Total_GMV DESC
    ) AS Seller_Rank,

    seller_id,
    seller_city,
    seller_state,
    Total_Orders,
    Unique_Products,
    Items_Sold,

    CAST(Total_GMV AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(Total_Freight AS DECIMAL(18,2))
        AS Total_Freight,

    CAST(Average_Item_Price AS DECIMAL(18,2))
        AS Average_Item_Price,

    CAST(
        Total_GMV * 100.0 /
        NULLIF(SUM(Total_GMV) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM Seller_Performance

ORDER BY Seller_Rank, seller_id;

-- Business Question 9:
-- How concentrated are sales among top sellers?

WITH Seller_Sales AS
(
    SELECT
        oi.seller_id,
        SUM(oi.price) AS Total_GMV

    FROM dbo.order_items AS oi

    INNER JOIN dbo.orders AS o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY oi.seller_id
),

Ranked_Sellers AS
(
    SELECT
        seller_id,
        Total_GMV,

        ROW_NUMBER() OVER (
            ORDER BY Total_GMV DESC, seller_id
        ) AS Seller_Rank

    FROM Seller_Sales
)

SELECT
    COUNT(*) AS Active_Sellers,

    CAST(SUM(Total_GMV) AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(
        SUM(CASE WHEN Seller_Rank <= 10
            THEN Total_GMV ELSE 0 END)
        AS DECIMAL(18,2)
    ) AS Top_10_Seller_GMV,

    CAST(
        SUM(CASE WHEN Seller_Rank <= 10
            THEN Total_GMV ELSE 0 END)
        * 100.0 / NULLIF(SUM(Total_GMV), 0)
        AS DECIMAL(10,2)
    ) AS Top_10_Contribution,

    CAST(
        SUM(CASE WHEN Seller_Rank <= 50
            THEN Total_GMV ELSE 0 END)
        * 100.0 / NULLIF(SUM(Total_GMV), 0)
        AS DECIMAL(10,2)
    ) AS Top_50_Contribution,

    CAST(
        SUM(CASE WHEN Seller_Rank <= 100
            THEN Total_GMV ELSE 0 END)
        * 100.0 / NULLIF(SUM(Total_GMV), 0)
        AS DECIMAL(10,2)
    ) AS Top_100_Contribution

FROM Ranked_Sellers;