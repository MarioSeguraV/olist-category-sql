-- Q1: income and orders by segment
-- Grain: line per segment
-- Filtered for PC, Peripherals, Office Headset, Printers

SELECT 
    bs.segment,
    COUNT(DISTINCT oi.order_id) as segment_total_orders,
    COUNT( oi.product_id) as segment_total_items,
    ROUND(SUM(oi.price), 2) as segment_total_income
FROM order_items as oi

INNER JOIN products as p
    ON oi.product_id = p.product_id
INNER JOIN category_translation as ct 
    ON p.product_category_name = ct.product_category_name
INNER JOIN brand_scope as bs
    ON bs.product_category_name_english = ct.product_category_name_english

GROUP BY bs.segment
ORDER BY segment_total_income DESC;

--Total income for all segments

SELECT ROUND(SUM(oi.price), 2) as total_income
FROM order_items as oi

INNER JOIN products as p
    ON oi.product_id = p.product_id
INNER JOIN category_translation as ct 
    ON p.product_category_name = ct.product_category_name
INNER JOIN brand_scope as bs
    ON bs.product_category_name_english = ct.product_category_name_english;

/* 
Total income for all segments was 1.19M BRL
Peripherals is the segment with the highest total income, followed by PC (76%/$912k & 18.7%/$223k).
    Audio represnts 4.2% of total income and Printing/Imaging represents less than 1% of total income.
PC has the highest item to income ratio, with a $1098 average item value.
*/ 