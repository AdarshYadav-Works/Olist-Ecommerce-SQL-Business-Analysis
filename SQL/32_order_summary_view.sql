USE Olist_Ecommerce;
GO

-- Create a reusable order-level analytical view

CREATE OR ALTER VIEW dbo.vw_Order_Summary
AS

WITH Order_Sales AS
(
    SELECT
        order_id,
        COUNT(*) AS Items_Sold,
        SUM(price) AS Order_GMV,
        SUM(freight_value) AS Order_Freight

    FROM dbo.order_items
    GROUP BY order_id
),

Order_Payments AS
(
    SELECT
        order_id,
        SUM(payment_value) AS Payment_Value

    FROM dbo.payments
    GROUP BY order_id
)

SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    COALESCE(os.Items_Sold, 0)
        AS Items_Sold,

    COALESCE(os.Order_GMV, 0)
        AS Order_GMV,

    COALESCE(os.Order_Freight, 0)
        AS Order_Freight,

    op.Payment_Value,

    DATEDIFF(
        DAY,
        o.order_purchase_timestamp,
        o.order_delivered_customer_date
    ) AS Delivery_Days,

    CASE
        WHEN o.order_status <> 'delivered'
            THEN 'Not Delivered'

        WHEN o.order_delivered_customer_date IS NULL
            OR o.order_estimated_delivery_date IS NULL
            THEN 'Unknown'

        WHEN CAST(o.order_delivered_customer_date AS DATE)
             <= CAST(o.order_estimated_delivery_date AS DATE)
            THEN 'On Time'

        ELSE 'Late'

    END AS Delivery_Status

FROM dbo.orders AS o

INNER JOIN dbo.customers AS c
    ON o.customer_id = c.customer_id

LEFT JOIN Order_Sales AS os
    ON o.order_id = os.order_id

LEFT JOIN Order_Payments AS op
    ON o.order_id = op.order_id;

GO

-- Preview the analytical view
SELECT TOP 10 *
FROM dbo.vw_Order_Summary;

-- Verify that the view contains one row per order
SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT order_id)
        AS Unique_Orders,

    COUNT(*) - COUNT(DISTINCT order_id)
        AS Duplicate_Orders

FROM dbo.vw_Order_Summary;

-- Validate executive financial KPIs
SELECT
    COUNT(*) AS Delivered_Orders,

    CAST(SUM(Order_GMV) AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(SUM(Order_Freight) AS DECIMAL(18,2))
        AS Total_Freight,

    CAST(SUM(Payment_Value) AS DECIMAL(18,2))
        AS Total_Payments

FROM dbo.vw_Order_Summary

WHERE order_status = 'delivered';

-- Regional sales using the analytical view

SELECT
    customer_state,
    COUNT(*) AS Delivered_Orders,

    CAST(SUM(Order_GMV) AS DECIMAL(18,2))
        AS Total_GMV

FROM dbo.vw_Order_Summary

WHERE order_status = 'delivered'

GROUP BY customer_state

ORDER BY Total_GMV DESC;