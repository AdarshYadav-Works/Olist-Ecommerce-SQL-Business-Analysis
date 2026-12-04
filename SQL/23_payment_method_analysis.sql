USE Olist_Ecommerce;
GO

-- Business Question 6:
-- Which payment methods contribute most to payment value?

WITH Payment_Analysis AS
(
    SELECT
        p.payment_type,

        COUNT(*) AS Payment_Transactions,

        COUNT(DISTINCT p.order_id)
            AS Unique_Orders,

        SUM(p.payment_value)
            AS Total_Payment_Value,

        AVG(p.payment_value)
            AS Average_Payment_Value,

        AVG(CAST(p.payment_installments
            AS DECIMAL(10,2)))
            AS Average_Installments

    FROM dbo.payments AS p

    INNER JOIN dbo.orders AS o
        ON p.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY p.payment_type
)

SELECT
    payment_type,
    Payment_Transactions,
    Unique_Orders,

    CAST(Total_Payment_Value AS DECIMAL(18,2))
        AS Total_Payment_Value,

    CAST(Average_Payment_Value AS DECIMAL(18,2))
        AS Average_Payment_Value,

    CAST(Average_Installments AS DECIMAL(10,2))
        AS Average_Installments,

    CAST(
        Payment_Transactions * 100.0 /
        NULLIF(SUM(Payment_Transactions) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Transaction_Percentage,

    CAST(
        Total_Payment_Value * 100.0 /
        NULLIF(SUM(Total_Payment_Value) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Payment_Value_Percentage

FROM Payment_Analysis

ORDER BY Total_Payment_Value DESC;

-- Business Question 7:
-- How do customers use credit card installments?

SELECT
    p.payment_installments,

    COUNT(*) AS Payment_Transactions,

    COUNT(DISTINCT p.order_id)
        AS Unique_Orders,

    CAST(SUM(p.payment_value) AS DECIMAL(18,2))
        AS Total_Payment_Value,

    CAST(AVG(p.payment_value) AS DECIMAL(18,2))
        AS Average_Payment_Value,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Transaction_Percentage

FROM dbo.payments AS p

INNER JOIN dbo.orders AS o
    ON p.order_id = o.order_id

WHERE o.order_status = 'delivered'
AND p.payment_type = 'credit_card'

GROUP BY p.payment_installments

ORDER BY p.payment_installments;