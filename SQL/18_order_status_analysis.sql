USE Olist_Ecommerce;
GO

-- Business Question 1:
-- What is the distribution of orders by status?

SELECT
    order_status,
    COUNT(*) AS Total_Orders,
    CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.orders)
        AS DECIMAL(10,2)
    ) AS Order_Percentage
FROM dbo.orders
GROUP BY order_status
ORDER BY Total_Orders DESC;