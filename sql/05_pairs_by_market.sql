-- Country view in SQL: top 10 pairs for UK orders and for orders from every
-- other country, ranked inside each market with ROW_NUMBER().

WITH
pairs AS (
    SELECT CASE WHEN o.Country = 'United Kingdom' THEN 'UK' ELSE 'Outside UK' END AS market,
           a.StockCode AS product_a,
           b.StockCode AS product_b,
           COUNT(*)    AS pair_orders
    FROM basket_lines a
    JOIN basket_lines b
      ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
    JOIN orders o ON o.InvoiceNo = a.InvoiceNo
    GROUP BY market, a.StockCode, b.StockCode
),
market_orders AS (
    SELECT CASE WHEN Country = 'United Kingdom' THEN 'UK' ELSE 'Outside UK' END AS market,
           COUNT(*) AS orders
    FROM orders
    GROUP BY market
),
ranked AS (
    SELECT p.*,
           ROW_NUMBER() OVER (PARTITION BY p.market
                              ORDER BY p.pair_orders DESC, p.product_a, p.product_b) AS rank_in_market
    FROM pairs p
)
SELECT r.market,
       r.rank_in_market,
       pa.Description AS name_a,
       pb.Description AS name_b,
       r.pair_orders,
       ROUND(100.0 * r.pair_orders / m.orders, 1) AS pct_of_market_orders
FROM ranked r
JOIN market_orders m ON m.market = r.market
JOIN products pa ON pa.StockCode = r.product_a
JOIN products pb ON pb.StockCode = r.product_b
WHERE r.rank_in_market <= 10
ORDER BY r.market DESC, r.rank_in_market;
