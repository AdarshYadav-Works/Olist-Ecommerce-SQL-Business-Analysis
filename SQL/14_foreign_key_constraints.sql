USE Olist_Ecommerce;
GO

-- 1. Orders -> Customers
ALTER TABLE dbo.orders
ADD CONSTRAINT FK_Orders_Customers
FOREIGN KEY (customer_id)
REFERENCES dbo.customers(customer_id);

-- 2. Order Items -> Orders
ALTER TABLE dbo.order_items
ADD CONSTRAINT FK_OrderItems_Orders
FOREIGN KEY (order_id)
REFERENCES dbo.orders(order_id);

-- 3. Order Items -> Products
ALTER TABLE dbo.order_items
ADD CONSTRAINT FK_OrderItems_Products
FOREIGN KEY (product_id)
REFERENCES dbo.products(product_id);

-- 4. Order Items -> Sellers
ALTER TABLE dbo.order_items
ADD CONSTRAINT FK_OrderItems_Sellers
FOREIGN KEY (seller_id)
REFERENCES dbo.sellers(seller_id);

-- 5. Payments -> Orders
ALTER TABLE dbo.payments
ADD CONSTRAINT FK_Payments_Orders
FOREIGN KEY (order_id)
REFERENCES dbo.orders(order_id);

-- 6. Reviews -> Orders
ALTER TABLE dbo.reviews
ADD CONSTRAINT FK_Reviews_Orders
FOREIGN KEY (order_id)
REFERENCES dbo.orders(order_id);


-- Verify created foreign key relationships
SELECT
    fk.name AS Foreign_Key_Name,
    OBJECT_NAME(fk.parent_object_id) AS Child_Table,
    OBJECT_NAME(fk.referenced_object_id) AS Parent_Table,
    CASE
        WHEN fk.is_disabled = 0 THEN 'Active'
        ELSE 'Disabled'
    END AS Constraint_Status,
    CASE
        WHEN fk.is_not_trusted = 0 THEN 'Trusted'
        ELSE 'Not Trusted'
    END AS Validation_Status
FROM sys.foreign_keys AS fk
ORDER BY Child_Table, Parent_Table;