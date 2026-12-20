-- Day 4 in SQL: for the 20 most frequent pairs, the share of their orders
-- placed in Sep-Dec, against the share of all orders in Sep-Dec.

WITH
top_pairs AS (
    SELECT a.StockCode AS product_a, b.StockCode AS product_b, COUNT(*) AS pair_orders
    FROM basket_lines a
    JOIN basket_lines b
      ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
    GROUP BY a.StockCode, b.StockCode
    ORDER BY pair_orders DESC, product_a, product_b
    LIMIT 20
),
-- every order that contains each top pair, with its month
pair_orders AS (
    SELECT tp.product_a, tp.product_b, o.order_month
    FROM top_pairs tp
    JOIN basket_lines a ON a.StockCode = tp.product_a
    JOIN basket_lines b ON b.StockCode = tp.product_b AND b.InvoiceNo = a.InvoiceNo
    JOIN orders o       ON o.InvoiceNo = a.InvoiceNo
),
baseline AS (
    SELECT AVG(CASE WHEN order_month >= 9 THEN 1.0 ELSE 0 END) AS sep_dec_share
    FROM orders
)
SELECT pa.Description AS name_a,
       pb.Description AS name_b,
       COUNT(*) AS pair_orders,
       ROUND(AVG(CASE WHEN po.order_month >= 9 THEN 1.0 ELSE 0 END), 3) AS sep_dec_share,
       ROUND((SELECT sep_dec_share FROM baseline), 3) AS all_orders_sep_dec_share
FROM pair_orders po
JOIN products pa ON pa.StockCode = po.product_a
JOIN products pb ON pb.StockCode = po.product_b
GROUP BY po.product_a, po.product_b
ORDER BY pair_orders DESC, po.product_a, po.product_b;
