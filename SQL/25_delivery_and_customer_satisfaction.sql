USE Olist_Ecommerce;
GO

-- Business Question 10:
-- How efficient is the delivery process?

WITH Delivery_Performance AS
(
    SELECT
        order_id,

        DATEDIFF(
            DAY,
            order_purchase_timestamp,
            order_delivered_customer_date
        ) AS Delivery_Days,

        DATEDIFF(
            DAY,
            order_delivered_customer_date,
            order_estimated_delivery_date
        ) AS Days_Before_Deadline,

        CASE
            WHEN CAST(order_delivered_customer_date AS DATE)
                 <= CAST(order_estimated_delivery_date AS DATE)
            THEN 'On Time'
            ELSE 'Late'
        END AS Delivery_Status

    FROM dbo.orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
)

SELECT
    COUNT(*) AS Valid_Deliveries,

    CAST(
        AVG(CAST(Delivery_Days AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS Average_Delivery_Days,

    SUM(CASE
        WHEN Delivery_Status = 'On Time'
        THEN 1 ELSE 0
    END) AS On_Time_Orders,

    SUM(CASE
        WHEN Delivery_Status = 'Late'
        THEN 1 ELSE 0
    END) AS Late_Orders,

    CAST(
        SUM(CASE WHEN Delivery_Status = 'On Time'
            THEN 1 ELSE 0 END)
        * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS On_Time_Delivery_Rate,

    CAST(
        SUM(CASE WHEN Delivery_Status = 'Late'
            THEN 1 ELSE 0 END)
        * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Late_Delivery_Rate

FROM Delivery_Performance;

-- Business Question 11:
-- Are delivery delays associated with lower ratings?

WITH Order_Reviews AS
(
    SELECT
        order_id,
        AVG(CAST(review_score AS DECIMAL(10,2)))
            AS Order_Average_Rating

    FROM dbo.reviews

    GROUP BY order_id
),

Delivery_Reviews AS
(
    SELECT
        o.order_id,

        CASE
            WHEN CAST(o.order_delivered_customer_date AS DATE)
                 <= CAST(o.order_estimated_delivery_date AS DATE)
            THEN 'On Time'
            ELSE 'Late'
        END AS Delivery_Status,

        r.Order_Average_Rating

    FROM dbo.orders AS o

    INNER JOIN Order_Reviews AS r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    Delivery_Status,

    COUNT(*) AS Reviewed_Orders,

    CAST(
        AVG(Order_Average_Rating)
        AS DECIMAL(10,2)
    ) AS Average_Review_Score,

    SUM(CASE
        WHEN Order_Average_Rating >= 4
        THEN 1 ELSE 0
    END) AS Positive_Rated_Orders,

    SUM(CASE
        WHEN Order_Average_Rating <= 2
        THEN 1 ELSE 0
    END) AS Negative_Rated_Orders,

    CAST(
        SUM(CASE WHEN Order_Average_Rating <= 2
            THEN 1 ELSE 0 END)
        * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Negative_Rating_Percentage

FROM Delivery_Reviews

GROUP BY Delivery_Status

ORDER BY Average_Review_Score DESC;