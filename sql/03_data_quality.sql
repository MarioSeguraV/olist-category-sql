-- Empty orders (with no items)
SELECT
    COUNT(DISTINCT o.order_id) as total_empty_orders
FROM orders as o
LEFT JOIN order_items as oi 
    ON o.order_id = oi.order_id
WHERE oi.product_id IS NULL;

SELECT
    o.order_status,
    COUNT(DISTINCT o.order_id) as total_empty_orders
FROM orders as o
LEFT JOIN order_items as oi 
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY total_empty_orders DESC;

/* 
 Out of 99k distinct orders, .78% weere empty orders (775). Out of which:
    1. 164 were properly cancelled.
    2. 603 were marked as unavailable, representing 99% of the "unavailable" orders (609).
    3. 5 were just created.
    4. 2 where invoiced and 1 shipped, which is a data quality issue, as they should have products in the order items.
        This should be excluded and further investigated. 
    5. Q01 and Q02 results are not affected by this, as they are filtered by product instead of orders.
*/

-- Products with no category & total sales/orders of products with no category
SELECT
    COUNT(DISTINCT p.product_id) as total_products_without_category
FROM products as p
WHERE p.product_category_name IS NULL;

SELECT
    COUNT(DISTINCT oi.order_id) as total_orders_without_category,
    SUM(oi.price) as total_sales_without_category
FROM order_items as oi
INNER JOIN products as p 
    ON oi.product_id = p.product_id
WHERE p.product_category_name IS NULL;

/* 
610 products have no category, representing 2% of all products (33k).
1451 orders were made under this products, representing 180k BRL (1.3%) in sales.
Q01 and Q02 might be affected by this, subvaluating sales, as they are filtered by product category. 
    This should be excluded and further investigated.
*/

-- Products without english translation
SELECT 
    COUNT(DISTINCT p.product_id) as total_products_without_translation
FROM products as p
LEFT JOIN category_translation as ct 
    ON p.product_category_name = ct.product_category_name
WHERE 
    p.product_category_name IS NOT NULL
    AND ct.product_category_name_english IS NULL;

SELECT 
    p.product_category_name as total_ct_without_translation,
    COUNT(DISTINCT p.product_id) as total_products_without_translation
FROM products as p
LEFT JOIN category_translation as ct 
    ON p.product_category_name = ct.product_category_name
WHERE 
    p.product_category_name IS NOT NULL
    AND ct.product_category_name_english IS NULL
    GROUP BY p.product_category_name;

/*
13 entries were found.
    Previous queries are affected by this, as 3 products belong to Gaming PCs. 
        This should be included in previous results.
    The remaining 10 products are not relevant for previous queries, as they belong to home products.
*/

-- Post-shipment orders with date issues
SELECT
    COUNT(DISTINCT o.order_id) as total_orders_with_date_issues
FROM orders as o
WHERE
    o.order_status IN ('delivered', 'shipped', 'invoiced') 
    AND o.order_purchase_timestamp  > o.order_delivered_customer_date;

/*
No orders were found with date issues, so previous queries are not affected by this.
*/