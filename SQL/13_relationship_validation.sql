USE Olist_Ecommerce;
GO

-- Check orphan records before creating foreign keys

SELECT
    'Orders -> Customers' AS Relationship,
    COUNT(*) AS Orphan_Records
FROM dbo.orders AS o
LEFT JOIN dbo.customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'Order Items -> Orders',
    COUNT(*)
FROM dbo.order_items AS oi
LEFT JOIN dbo.orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Order Items -> Products',
    COUNT(*)
FROM dbo.order_items AS oi
LEFT JOIN dbo.products AS p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'Order Items -> Sellers',
    COUNT(*)
FROM dbo.order_items AS oi
LEFT JOIN dbo.sellers AS s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
    'Payments -> Orders',
    COUNT(*)
FROM dbo.payments AS p
LEFT JOIN dbo.orders AS o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Reviews -> Orders',
    COUNT(*)
FROM dbo.reviews AS r
LEFT JOIN dbo.orders AS o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;