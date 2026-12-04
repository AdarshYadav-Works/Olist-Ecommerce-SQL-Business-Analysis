USE Olist_Ecommerce;
GO

-- Business Question 12:
-- How can customers be segmented using RFM analysis?

-- Step 1: Establish a historical reference date
DECLARE @Analysis_Date DATE;

SELECT @Analysis_Date =
    DATEADD(DAY, 1, CAST(MAX(order_purchase_timestamp) AS DATE))
FROM dbo.orders
WHERE order_status = 'delivered';

-- Step 2: Aggregate merchandise sales per order
;WITH Order_Sales AS
(
    SELECT
        order_id,
        SUM(price) AS Order_GMV
    FROM dbo.order_items
    GROUP BY order_id
),

-- Step 3: Calculate RFM metrics
Customer_RFM AS
(
    SELECT
        c.customer_unique_id,

        DATEDIFF(
            DAY,
            MAX(o.order_purchase_timestamp),
            @Analysis_Date
        ) AS Recency,

        COUNT(*) AS Frequency,

        SUM(COALESCE(os.Order_GMV, 0)) AS Monetary

    FROM dbo.customers AS c

    INNER JOIN dbo.orders AS o
        ON c.customer_id = o.customer_id

    LEFT JOIN Order_Sales AS os
        ON o.order_id = os.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
),

-- Step 4: Assign RFM scores
RFM_Scores AS
(
    SELECT
        *,

        CASE
            WHEN Recency <= 90 THEN 3
            WHEN Recency <= 180 THEN 2
            ELSE 1
        END AS R_Score,

        CASE
            WHEN Frequency >= 3 THEN 3
            WHEN Frequency = 2 THEN 2
            ELSE 1
        END AS F_Score,

        CASE
            WHEN Monetary >= 250 THEN 3
            WHEN Monetary >= 100 THEN 2
            ELSE 1
        END AS M_Score

    FROM Customer_RFM
),

-- Step 5: Segment customers
Customer_Segments AS
(
    SELECT
        *,

        CONCAT(R_Score, F_Score, M_Score) AS RFM_Score,

        CASE
            WHEN R_Score = 3
                 AND F_Score >= 2
                 AND M_Score = 3
                THEN 'Champions'

            WHEN R_Score = 1
                 AND F_Score >= 2
                THEN 'At-Risk Repeat Customers'

            WHEN F_Score >= 2
                THEN 'Other Repeat Customers'

            WHEN R_Score = 3
                THEN 'Recent One-Time Customers'

            WHEN R_Score = 1
                THEN 'Inactive One-Time Customers'

            ELSE 'Other One-Time Customers'

        END AS Customer_Segment

    FROM RFM_Scores
)

-- Step 6: Generate segment-level business insights
SELECT
    Customer_Segment,

    COUNT(*) AS Total_Customers,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Customer_Percentage,

    CAST(
        AVG(CAST(Recency AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS Average_Recency_Days,

    CAST(
        AVG(CAST(Frequency AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS Average_Frequency,

    CAST(SUM(Monetary) AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(AVG(Monetary) AS DECIMAL(18,2))
        AS Average_Customer_Value,

    CAST(
        SUM(Monetary) * 100.0 /
        NULLIF(SUM(SUM(Monetary)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS GMV_Contribution_Percentage

FROM Customer_Segments

GROUP BY Customer_Segment

ORDER BY Total_GMV DESC;