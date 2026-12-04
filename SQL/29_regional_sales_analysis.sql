USE Olist_Ecommerce;
GO

-- Business Question 15:
-- Which customer states generate the highest sales?

-- Step 1: Calculate sales at order level
WITH Order_Sales AS
(
    SELECT
        order_id,
        SUM(price) AS Order_GMV,
        SUM(freight_value) AS Order_Freight,
        COUNT(*) AS Items_Sold
    FROM dbo.order_items
    GROUP BY order_id
),

-- Step 2: Calculate regional performance
Regional_Sales AS
(
    SELECT
        c.customer_state,

        COUNT(DISTINCT c.customer_unique_id)
            AS Unique_Customers,

        COUNT(*) AS Delivered_Orders,

        COUNT(os.order_id) AS Sales_Orders,

        SUM(COALESCE(os.Items_Sold, 0))
            AS Total_Items_Sold,

        SUM(COALESCE(os.Order_GMV, 0))
            AS Total_GMV,

        SUM(COALESCE(os.Order_Freight, 0))
            AS Total_Freight

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    LEFT JOIN Order_Sales AS os
        ON o.order_id = os.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_state
)

-- Step 3: Rank states and calculate regional KPIs
SELECT
    DENSE_RANK() OVER (
        ORDER BY Total_GMV DESC
    ) AS State_Rank,

    customer_state,
    Unique_Customers,
    Delivered_Orders,
    Total_Items_Sold,

    CAST(Total_GMV AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(Total_Freight AS DECIMAL(18,2))
        AS Total_Freight,

    CAST(
        Total_GMV / NULLIF(Sales_Orders, 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value,

    CAST(
        Total_GMV / NULLIF(Unique_Customers, 0)
        AS DECIMAL(18,2)
    ) AS GMV_Per_Customer,

    CAST(
        Total_Freight * 100.0 /
        NULLIF(Total_GMV, 0)
        AS DECIMAL(10,2)
    ) AS Freight_To_GMV_Percentage,

    CAST(
        Total_GMV * 100.0 /
        NULLIF(SUM(Total_GMV) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM Regional_Sales

ORDER BY State_Rank, customer_state;

-- Business Question 16:
-- Which customer states experience more delivery delays?

SELECT
    c.customer_state,

    COUNT(*) AS Valid_Deliveries,

    CAST(
        AVG(CAST(
            DATEDIFF(
                DAY,
                o.order_purchase_timestamp,
                o.order_delivered_customer_date
            ) AS DECIMAL(10,2)
        ))
        AS DECIMAL(10,2)
    ) AS Average_Delivery_Days,

    SUM(CASE
        WHEN CAST(o.order_delivered_customer_date AS DATE)
             > CAST(o.order_estimated_delivery_date AS DATE)
        THEN 1 ELSE 0
    END) AS Late_Orders,

    CAST(
        SUM(CASE
            WHEN CAST(o.order_delivered_customer_date AS DATE)
                 > CAST(o.order_estimated_delivery_date AS DATE)
            THEN 1 ELSE 0
        END) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Late_Delivery_Rate

FROM dbo.orders AS o

INNER JOIN dbo.customers AS c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL
AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY c.customer_state

ORDER BY Late_Delivery_Rate DESC;