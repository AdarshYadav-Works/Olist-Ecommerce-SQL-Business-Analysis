USE Olist_Ecommerce;
GO

-- Final data quality assessment

SELECT
    'Negative Product Prices' AS Quality_Check,
    COUNT(*) AS Affected_Records
FROM dbo.order_items
WHERE price < 0

UNION ALL

SELECT
    'Negative Freight Values',
    COUNT(*)
FROM dbo.order_items
WHERE freight_value < 0

UNION ALL

SELECT
    'Negative Payment Values',
    COUNT(*)
FROM dbo.payments
WHERE payment_value < 0

UNION ALL

SELECT
    'Zero Payment Values',
    COUNT(*)
FROM dbo.payments
WHERE payment_value = 0

UNION ALL

SELECT
    'Invalid Review Scores',
    COUNT(*)
FROM dbo.reviews
WHERE review_score NOT BETWEEN 1 AND 5

UNION ALL

SELECT
    'Delivery Before Purchase',
    COUNT(*)
FROM dbo.orders
WHERE order_delivered_customer_date
      < order_purchase_timestamp

UNION ALL

SELECT
    'Delivered Orders Without Delivery Date',
    COUNT(*)
FROM dbo.orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NULL

UNION ALL

SELECT
    'Orders Without Payment Records',
    COUNT(*)
FROM dbo.orders AS o
LEFT JOIN dbo.payments AS p
    ON o.order_id = p.order_id
WHERE p.order_id IS NULL

UNION ALL

SELECT
    'Orders Without Order Items',
    COUNT(*)
FROM dbo.orders AS o
LEFT JOIN dbo.order_items AS oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;