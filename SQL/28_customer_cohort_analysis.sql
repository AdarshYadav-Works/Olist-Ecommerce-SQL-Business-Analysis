USE Olist_Ecommerce;
GO

-- Business Question 14:
-- How does customer retention change after
-- the first purchase month?

-- Conservatively exclude the final observed month
DECLARE @Observation_End DATE;

SELECT @Observation_End =
    DATEFROMPARTS(
        YEAR(MAX(order_purchase_timestamp)),
        MONTH(MAX(order_purchase_timestamp)),
        1
    )
FROM dbo.orders
WHERE order_status = 'delivered';

-- Step 1: Identify customer purchase months
;WITH Customer_Activity AS
(
    SELECT DISTINCT
        c.customer_unique_id,

        DATEFROMPARTS(
            YEAR(o.order_purchase_timestamp),
            MONTH(o.order_purchase_timestamp),
            1
        ) AS Purchase_Month

    FROM dbo.orders AS o

    INNER JOIN dbo.customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp < @Observation_End
),

-- Step 2: Identify each customer's first purchase month
First_Purchase AS
(
    SELECT
        customer_unique_id,
        MIN(Purchase_Month) AS Cohort_Month

    FROM Customer_Activity

    GROUP BY customer_unique_id
),

-- Step 3: Calculate months since first purchase
Cohort_Activity AS
(
    SELECT
        ca.customer_unique_id,
        fp.Cohort_Month,

        DATEDIFF(
            MONTH,
            fp.Cohort_Month,
            ca.Purchase_Month
        ) AS Month_Number

    FROM Customer_Activity AS ca

    INNER JOIN First_Purchase AS fp
        ON ca.customer_unique_id = fp.customer_unique_id
),

-- Step 4: Calculate cohort size and returning customers
Cohort_Summary AS
(
    SELECT
        Cohort_Month,

        SUM(CASE WHEN Month_Number = 0
            THEN 1 ELSE 0 END) AS Cohort_Size,

        SUM(CASE WHEN Month_Number = 1
            THEN 1 ELSE 0 END) AS M1,

        SUM(CASE WHEN Month_Number = 2
            THEN 1 ELSE 0 END) AS M2,

        SUM(CASE WHEN Month_Number = 3
            THEN 1 ELSE 0 END) AS M3,

        SUM(CASE WHEN Month_Number = 4
            THEN 1 ELSE 0 END) AS M4,

        SUM(CASE WHEN Month_Number = 5
            THEN 1 ELSE 0 END) AS M5,

        SUM(CASE WHEN Month_Number = 6
            THEN 1 ELSE 0 END) AS M6

    FROM Cohort_Activity

    GROUP BY Cohort_Month
)

-- Step 5: Calculate monthly retention percentages
SELECT
    Cohort_Month,
    Cohort_Size,

    CAST(100.00 AS DECIMAL(10,2)) AS Month_0,

    CASE WHEN DATEADD(MONTH, 1, Cohort_Month)
              < @Observation_End
        THEN CAST(M1 * 100.0 / NULLIF(Cohort_Size, 0)
            AS DECIMAL(10,2))
    END AS Month_1,

    CASE WHEN DATEADD(MONTH, 2, Cohort_Month)
              < @Observation_End
        THEN CAST(M2 * 100.0 / NULLIF(Cohort_Size, 0)
            AS DECIMAL(10,2))
    END AS Month_2,

    CASE WHEN DATEADD(MONTH, 3, Cohort_Month)
              < @Observation_End
        THEN CAST(M3 * 100.0 / NULLIF(Cohort_Size, 0)
            AS DECIMAL(10,2))
    END AS Month_3,

    CASE WHEN DATEADD(MONTH, 4, Cohort_Month)
              < @Observation_End
        THEN CAST(M4 * 100.0 / NULLIF(Cohort_Size, 0)
            AS DECIMAL(10,2))
    END AS Month_4,

    CASE WHEN DATEADD(MONTH, 5, Cohort_Month)
              < @Observation_End
        THEN CAST(M5 * 100.0 / NULLIF(Cohort_Size, 0)
            AS DECIMAL(10,2))
    END AS Month_5,

    CASE WHEN DATEADD(MONTH, 6, Cohort_Month)
              < @Observation_End
        THEN CAST(M6 * 100.0 / NULLIF(Cohort_Size, 0)
            AS DECIMAL(10,2))
    END AS Month_6

FROM Cohort_Summary

WHERE Cohort_Month >= '2017-01-01'

ORDER BY Cohort_Month;