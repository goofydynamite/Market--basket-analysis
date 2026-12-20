-- Day 4 in SQL: top 20 one-way suggestions by co-purchase rate.
-- Rate A -> B = orders with both / orders with A. It is one-way, so every pair
-- is turned into two rows (A -> B and B -> A) with UNION ALL.
-- Only pairs in 100+ orders, because rare products give unreliable 100% rates.

WITH
product_orders AS (
    SELECT StockCode, COUNT(*) AS n
    FROM basket_lines
    GROUP BY StockCode
),
pairs AS (
    SELECT a.StockCode AS product_a, b.StockCode AS product_b, COUNT(*) AS pair_orders
    FROM basket_lines a
    JOIN basket_lines b
      ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
    GROUP BY a.StockCode, b.StockCode
    HAVING COUNT(*) >= 100
),
-- both directions of every pair
directions AS (
    SELECT product_a AS trigger_code, product_b AS add_code, pair_orders FROM pairs
    UNION ALL
    SELECT product_b, product_a, pair_orders FROM pairs
),
-- rate and lift for each direction
scored AS (
    SELECT d.trigger_code,
           d.add_code,
           d.pair_orders,
           t.n AS trigger_orders,
           1.0 * d.pair_orders / t.n AS rate,
           1.0 * d.pair_orders * (SELECT COUNT(*) FROM orders) / (t.n * s.n) AS lift
    FROM directions d
    JOIN product_orders t ON t.StockCode = d.trigger_code
    JOIN product_orders s ON s.StockCode = d.add_code
),
-- keep the stronger direction of each pair, like the pandas version
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY MIN(trigger_code, add_code), MAX(trigger_code, add_code)
               ORDER BY rate DESC
           ) AS rn
    FROM scored
)
SELECT pt.Description AS if_bought,
       pa.Description AS also_bought,
       r.pair_orders,
       r.trigger_orders,
       ROUND(r.rate, 4) AS rate,
       ROUND(r.lift, 1) AS lift
FROM ranked r
JOIN products pt ON pt.StockCode = r.trigger_code
JOIN products pa ON pa.StockCode = r.add_code
WHERE r.rn = 1
ORDER BY r.rate DESC, r.pair_orders DESC
LIMIT 20;
