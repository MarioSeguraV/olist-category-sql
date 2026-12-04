-- Q4: monthly income and orders by segment
-- Grain: line per segment and month
-- Filtered for PC, Peripherals, Office Headset, Printers. Delivered orders only.

SELECT
    bs.segment,
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE as order_month,
    COUNT(DISTINCT oi.order_id) as total_segment_orders,
    ROUND(SUM(oi.price), 2) as total_segment_income
FROM orders as o

INNER JOIN order_items as oi
    ON o.order_id = oi.order_id
INNER JOIN products as p
    ON oi.product_id = p.product_id
INNER JOIN category_translation as ct
    ON p.product_category_name = ct.product_category_name
INNER JOIN brand_scope as bs
    ON bs.product_category_name_english = ct.product_category_name_english

WHERE o.order_status = 'delivered'
GROUP BY bs.segment, order_month
ORDER BY total_segment_income DESC
LIMIT 5; --segment, order_month ASC;

/*
Greatest icnome comes from peripherals in the following particular months: 
order_month │  total_segment_income │
├───────────┼───────────────────────┤
2018-02-01  │             100131.99 │
2018-03-01  │              84708.39 │
2018-01-01  │              80503.87 │
2017-11-01  │              69676.32 │
2018-04-01  │               57370.9.│
*/