USE Olist_Ecommerce;
GO

-- Business Question 4:
-- Which product categories generate the highest sales?

WITH Category_Sales AS
(
    SELECT
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS Product_Category,

        COUNT(DISTINCT oi.product_id)
            AS Unique_Products,

        COUNT(DISTINCT oi.order_id)
            AS Total_Orders,

        COUNT(*) AS Items_Sold,

        SUM(oi.price) AS Total_GMV,

        SUM(oi.freight_value) AS Total_Freight,

        AVG(oi.price) AS Average_Item_Price

    FROM dbo.order_items AS oi

    INNER JOIN dbo.orders AS o
        ON oi.order_id = o.order_id

    INNER JOIN dbo.products AS p
        ON oi.product_id = p.product_id

    LEFT JOIN dbo.category_translation AS ct
        ON p.product_category_name =
           ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        )
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY Total_GMV DESC
    ) AS Category_Rank,

    Product_Category,
    Unique_Products,
    Total_Orders,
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

FROM Category_Sales

ORDER BY Category_Rank, Product_Category;