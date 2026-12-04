USE Olist_Ecommerce;
GO

-- Business Question 5:
-- How do one-time and repeat customers contribute to sales?

-- Step 1: Calculate merchandise value per order
WITH Order_Sales AS
(
    SELECT
        order_id,
        SUM(price) AS Order_GMV
    FROM dbo.order_items
    GROUP BY order_id
),

-- Step 2: Calculate customer-level performance
Customer_Behavior AS
(
    SELECT
        c.customer_unique_id,

        COUNT(*) AS Total_Orders,

        SUM(COALESCE(os.Order_GMV, 0))
            AS Customer_GMV

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    LEFT JOIN Order_Sales AS os
        ON o.order_id = os.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
),

-- Step 3: Segment customers
Customer_Segments AS
(
    SELECT
        customer_unique_id,
        Total_Orders,
        Customer_GMV,

        CASE
            WHEN Total_Orders = 1
                THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS Customer_Segment

    FROM Customer_Behavior
)

-- Step 4: Calculate segment-level KPIs
SELECT
    Customer_Segment,

    COUNT(*) AS Total_Customers,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Customer_Percentage,

    SUM(Total_Orders) AS Total_Orders,

    CAST(
        AVG(CAST(Total_Orders AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS Average_Orders_Per_Customer,

    CAST(SUM(Customer_GMV) AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(AVG(Customer_GMV) AS DECIMAL(18,2))
        AS Average_Customer_Value,

    CAST(
        SUM(Customer_GMV) * 100.0 /
        NULLIF(SUM(SUM(Customer_GMV)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Sales_Contribution_Percentage

FROM Customer_Segments

GROUP BY Customer_Segment

ORDER BY Total_Customers DESC;