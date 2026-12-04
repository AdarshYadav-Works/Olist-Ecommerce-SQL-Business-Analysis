USE Olist_Ecommerce;
GO

-- Business Question 17:
-- Do recorded payments match merchandise
-- and freight values?

DROP TABLE IF EXISTS #Payment_Reconciliation;

-- Step 1: Aggregate order items
WITH Order_Sales AS
(
    SELECT
        order_id,

        CAST(SUM(price) AS DECIMAL(19,2))
            AS Order_GMV,

        CAST(SUM(freight_value) AS DECIMAL(19,2))
            AS Order_Freight

    FROM dbo.order_items
    GROUP BY order_id
),

-- Step 2: Aggregate payment records
Order_Payments AS
(
    SELECT
        order_id,

        CAST(SUM(payment_value) AS DECIMAL(19,2))
            AS Actual_Payment

    FROM dbo.payments
    GROUP BY order_id
),

-- Step 3: Calculate expected payment
Reconciliation AS
(
    SELECT
        o.order_id,

        os.Order_GMV,
        os.Order_Freight,

        CAST(
            os.Order_GMV + os.Order_Freight
            AS DECIMAL(19,2)
        ) AS Expected_Payment,

        op.Actual_Payment

    FROM dbo.orders AS o

    LEFT JOIN Order_Sales AS os
        ON o.order_id = os.order_id

    LEFT JOIN Order_Payments AS op
        ON o.order_id = op.order_id

    WHERE o.order_status = 'delivered'
)

-- Step 4: Classify financial differences
SELECT
    *,

    CAST(
        Actual_Payment - Expected_Payment
        AS DECIMAL(19,2)
    ) AS Payment_Difference,

    CASE
        WHEN Expected_Payment IS NULL
            AND Actual_Payment IS NULL
            THEN 'Both Records Missing'

        WHEN Expected_Payment IS NULL
            THEN 'Missing Order Items'

        WHEN Actual_Payment IS NULL
            THEN 'Missing Payment'

        WHEN ABS(Actual_Payment
                 - Expected_Payment) <= 0.01
            THEN 'Matched'

        WHEN Actual_Payment > Expected_Payment
            THEN 'Above Expected'

        ELSE 'Below Expected'

    END AS Reconciliation_Status

INTO #Payment_Reconciliation
FROM Reconciliation;


-- Step 5: Executive reconciliation summary
SELECT
    COUNT(*) AS Total_Orders,

    SUM(Expected_Payment)
        AS Total_Expected_Payment,

    SUM(Actual_Payment)
        AS Total_Actual_Payment,

    SUM(COALESCE(Actual_Payment, 0)
        - COALESCE(Expected_Payment, 0))
        AS Net_Difference,

    SUM(ABS(Payment_Difference))
        AS Total_Absolute_Difference

FROM #Payment_Reconciliation;


-- Step 6: Reconciliation status distribution
SELECT
    Reconciliation_Status,

    COUNT(*) AS Total_Orders,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Order_Percentage,

    SUM(Expected_Payment)
        AS Expected_Payment,

    SUM(Actual_Payment)
        AS Actual_Payment,

    SUM(Payment_Difference)
        AS Net_Difference

FROM #Payment_Reconciliation

GROUP BY Reconciliation_Status

ORDER BY Total_Orders DESC;


-- Step 7: Identify the largest discrepancies
SELECT TOP 10
    order_id,
    Order_GMV,
    Order_Freight,
    Expected_Payment,
    Actual_Payment,
    Payment_Difference,
    Reconciliation_Status

FROM #Payment_Reconciliation

WHERE Reconciliation_Status IN
    ('Above Expected', 'Below Expected')

ORDER BY ABS(Payment_Difference) DESC,
         order_id;