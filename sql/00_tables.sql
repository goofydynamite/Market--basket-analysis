-- Tables the queries use. The notebook loads them from the cleaned pandas data.
--
-- basket_lines: one row per product per order (duplicates inside an order removed)
--   InvoiceNo   TEXT
--   StockCode   TEXT
--
-- orders: one row per order
--   InvoiceNo    TEXT
--   order_month  INTEGER   1-12
--   Country      TEXT
--   CustomerID   INTEGER
--   order_value  REAL      sum of Quantity x UnitPrice
--
-- products: one row per product
--   StockCode    TEXT
--   Description  TEXT      most common name for the code

CREATE INDEX IF NOT EXISTS ix_lines_invoice ON basket_lines (InvoiceNo, StockCode);
CREATE INDEX IF NOT EXISTS ix_lines_product ON basket_lines (StockCode, InvoiceNo);
CREATE INDEX IF NOT EXISTS ix_orders ON orders (InvoiceNo);
