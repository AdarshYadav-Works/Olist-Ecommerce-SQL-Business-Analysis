USE Olist_Ecommerce;
GO

-- Business Question 13:
-- How concentrated are marketplace sales among
-- customers, products and sellers?

-- Step 1: Prepare delivered sales data
WITH Delivered_Sales AS
(
    SELECT
        c.customer_unique_id,
        oi.product_id,
        oi.seller_id,
        oi.price

    FROM dbo.order_items AS oi

    INNER JOIN dbo.orders AS o
        ON oi.order_id = o.order_id

    INNER JOIN dbo.customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
),

-- Step 2: Aggregate sales by entity
Entity_Sales AS
(
    SELECT
        'Customers' AS Entity_Type,
        customer_unique_id AS Entity_ID,
        SUM(price) AS Total_GMV
    FROM Delivered_Sales
    GROUP BY customer_unique_id

    UNION ALL

    SELECT
        'Products',
        product_id,
        SUM(price)
    FROM Delivered_Sales
    GROUP BY product_id

    UNION ALL

    SELECT
        'Sellers',
        seller_id,
        SUM(price)
    FROM Delivered_Sales
    GROUP BY seller_id
),

-- Step 3: Rank each entity group
Ranked_Entities AS
(
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY Entity_Type
            ORDER BY Total_GMV DESC, Entity_ID
        ) AS Entity_Rank,

        COUNT(*) OVER (
            PARTITION BY Entity_Type
        ) AS Total_Entities,

        SUM(Total_GMV) OVER (
            PARTITION BY Entity_Type
        ) AS Overall_GMV,

        SUM(Total_GMV) OVER (
            PARTITION BY Entity_Type
            ORDER BY Total_GMV DESC, Entity_ID
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS Cumulative_GMV

    FROM Entity_Sales
),

-- Step 4: Calculate concentration metrics
Pareto_Summary AS
(
    SELECT
        Entity_Type,

        MAX(Total_Entities) AS Total_Entities,

        MAX(Overall_GMV) AS Overall_GMV,

        SUM(CASE
            WHEN Entity_Rank <= CEILING(
                Total_Entities * 0.20
            )
            THEN Total_GMV ELSE 0
        END) AS Top_20_Percent_GMV,

        MIN(CASE
            WHEN Cumulative_GMV >= Overall_GMV * 0.80
            THEN Entity_Rank
        END) AS Entities_For_80_Percent

    FROM Ranked_Entities

    GROUP BY Entity_Type
)

-- Step 5: Generate final Pareto results
SELECT
    Entity_Type,
    Total_Entities,

    CAST(Overall_GMV AS DECIMAL(18,2))
        AS Total_GMV,

    CAST(Top_20_Percent_GMV AS DECIMAL(18,2))
        AS Top_20_Percent_GMV,

    CAST(
        Top_20_Percent_GMV * 100.0 /
        NULLIF(Overall_GMV, 0)
        AS DECIMAL(10,2)
    ) AS Top_20_Sales_Contribution,

    Entities_For_80_Percent,

    CAST(
        Entities_For_80_Percent * 100.0 /
        NULLIF(Total_Entities, 0)
        AS DECIMAL(10,2)
    ) AS Entity_Percentage_For_80_GMV

FROM Pareto_Summary

ORDER BY Entity_Type;