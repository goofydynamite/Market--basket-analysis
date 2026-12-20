-- Day 2 in SQL: how many orders each product is in, and its share of all orders.
-- This is the denominator for co-purchase rate.

WITH product_orders AS (
    SELECT StockCode, COUNT(*) AS orders_with_product
    FROM basket_lines
    GROUP BY StockCode
)
SELECT po.StockCode,
       p.Description,
       po.orders_with_product,
       ROUND(100.0 * po.orders_with_product / (SELECT COUNT(*) FROM orders), 1) AS share_of_orders_pct
FROM product_orders po
JOIN products p ON p.StockCode = po.StockCode
ORDER BY po.orders_with_product DESC, po.StockCode
LIMIT 10;
