USE Olist_Ecommerce;
GO

-- Business Question 3:
-- How does sales performance change monthly?

WITH Monthly_Sales AS
(
    SELECT
        DATEFROMPARTS(
            YEAR(o.order_purchase_timestamp),
            MONTH(o.order_purchase_timestamp),
            1
        ) AS Sales_Month,

        COUNT(DISTINCT o.order_id) AS Total_Orders,

        COUNT(*) AS Total_Items_Sold,

        SUM(oi.price) AS Monthly_GMV,

        SUM(oi.freight_value) AS Monthly_Freight

    FROM dbo.orders AS o

    INNER JOIN dbo.order_items AS oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        YEAR(o.order_purchase_timestamp),
        MONTH(o.order_purchase_timestamp)
),

Sales_Growth AS
(
    SELECT
        *,
        LAG(Monthly_GMV) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Month_GMV,

        LAG(Sales_Month) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Month

    FROM Monthly_Sales
)

SELECT
    Sales_Month,
    Total_Orders,
    Total_Items_Sold,

    CAST(Monthly_GMV AS DECIMAL(18,2))
        AS Monthly_GMV,

    CAST(Monthly_Freight AS DECIMAL(18,2))
        AS Monthly_Freight,

    CAST(
        Monthly_GMV / NULLIF(Total_Orders, 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value,

    CAST(Previous_Month_GMV AS DECIMAL(18,2))
        AS Previous_Month_GMV,

    CASE
        WHEN DATEDIFF(
            MONTH, Previous_Month, Sales_Month
        ) = 1
        THEN CAST(
            (Monthly_GMV - Previous_Month_GMV)
            * 100.0 /
            NULLIF(Previous_Month_GMV, 0)
            AS DECIMAL(10,2)
        )
        ELSE NULL
    END AS MoM_Growth_Percentage

FROM Sales_Growth

ORDER BY Sales_Month;

-- Verify dataset date coverage
SELECT
    MIN(order_purchase_timestamp) AS First_Order_Date,
    MAX(order_purchase_timestamp) AS Last_Order_Date,
    COUNT(DISTINCT YEAR(order_purchase_timestamp))
        AS Total_Years
FROM dbo.orders;