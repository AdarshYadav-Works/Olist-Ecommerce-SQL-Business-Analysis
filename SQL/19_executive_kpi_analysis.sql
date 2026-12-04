USE Olist_Ecommerce;
GO

-- Business Question 2:
-- What are the key business performance indicators?

WITH Order_KPIs AS
(
    SELECT
        COUNT(*) AS Total_Orders,

        SUM(CASE
            WHEN order_status = 'delivered'
            THEN 1 ELSE 0
        END) AS Delivered_Orders,

        SUM(CASE
            WHEN order_status = 'canceled'
            THEN 1 ELSE 0
        END) AS Cancelled_Orders

    FROM dbo.orders
),

Sales_KPIs AS
(
    SELECT
        SUM(oi.price) AS Total_GMV,
        SUM(oi.freight_value) AS Total_Freight,
        COUNT(DISTINCT oi.order_id) AS Sales_Orders

    FROM dbo.order_items AS oi
    INNER JOIN dbo.orders AS o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'
),

Payment_KPIs AS
(
    SELECT
        SUM(p.payment_value) AS Total_Payments

    FROM dbo.payments AS p
    INNER JOIN dbo.orders AS o
        ON p.order_id = o.order_id

    WHERE o.order_status = 'delivered'
),

Customer_KPIs AS
(
    SELECT
        COUNT(DISTINCT c.customer_unique_id)
            AS Unique_Customers

    FROM dbo.customers AS c
    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
)

SELECT
    o.Total_Orders,
    o.Delivered_Orders,
    o.Cancelled_Orders,

    CAST(
        o.Delivered_Orders * 100.0 /
        NULLIF(o.Total_Orders, 0)
        AS DECIMAL(10,2)
    ) AS Delivery_Success_Rate,

    CAST(
        o.Cancelled_Orders * 100.0 /
        NULLIF(o.Total_Orders, 0)
        AS DECIMAL(10,2)
    ) AS Cancellation_Rate,

    CAST(s.Total_GMV AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(s.Total_Freight AS DECIMAL(18,2))
        AS Total_Freight,

    CAST(p.Total_Payments AS DECIMAL(18,2))
        AS Total_Payment_Value,

    CAST(
        s.Total_GMV / NULLIF(s.Sales_Orders, 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value,

    c.Unique_Customers,

    CAST(
        s.Total_GMV / NULLIF(c.Unique_Customers, 0)
        AS DECIMAL(18,2)
    ) AS ARPU_GMV_Based

FROM Order_KPIs AS o
CROSS JOIN Sales_KPIs AS s
CROSS JOIN Payment_KPIs AS p
CROSS JOIN Customer_KPIs AS c;