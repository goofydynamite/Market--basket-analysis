-- Market basket pair counts in SQL (SQLite).
-- Same logic as the pandas version in the notebook, used as a cross-check.
-- Day 4 in SQL: top 20 pairs by frequency. Tables are described in 00_tables.sql.

WITH
-- 1. How many orders each product appears in
product_orders AS (
    SELECT StockCode, COUNT(*) AS orders_with_product
    FROM basket_lines
    GROUP BY StockCode
),

-- 2. Every pair of different products in the same order.
--    a.StockCode < b.StockCode keeps each pair once (A,B but not B,A)
--    and drops self-pairs (A,A). This is itertools.combinations in SQL.
pairs AS (
    SELECT a.StockCode AS product_a,
           b.StockCode AS product_b,
           COUNT(*)    AS pair_orders
    FROM basket_lines a
    JOIN basket_lines b
      ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
    GROUP BY a.StockCode, b.StockCode
)

-- 3. Join the product counts back on for both sides and work out the rates
SELECT p.product_a,
       p.product_b,
       p.pair_orders,
       pa.orders_with_product                          AS orders_with_a,
       pb.orders_with_product                          AS orders_with_b,
       ROUND(1.0 * p.pair_orders / pa.orders_with_product, 4) AS rate_a_to_b,
       ROUND(1.0 * p.pair_orders / pb.orders_with_product, 4) AS rate_b_to_a
FROM pairs p
JOIN product_orders pa ON pa.StockCode = p.product_a
JOIN product_orders pb ON pb.StockCode = p.product_b
ORDER BY p.pair_orders DESC, p.product_a, p.product_b
LIMIT 20;
