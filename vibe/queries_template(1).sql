-- =============================================================================
-- Vibe Retail Capstone — SQL Extraction Template
-- Group: [NUMBER]   Members: [NAMES]
-- =============================================================================
-- Instructions:
--   1. Use AI (vibe programming) to HELP draft queries — document prompts in Prompt Log
--   2. Fix syntax/logic yourself; add comments explaining each query
--   3. Requirements: JOIN 2+ tables, KPIs, GROUP BY, HAVING where applicable
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Query 1: Join all three tables — sales detail with product & store names
-- KPI: line-level sales for downstream analysis
-- -----------------------------------------------------------------------------
-- TODO: Write SELECT ... FROM sales s
--       JOIN products p ON ...
SELECT
	s.sale_id,
	s.sale_date,
	s.store_id,
	st.store_location,
	s.product_id,
	p.product_name,
	p.category,
	s.quantity,
	s.total_amount,
	p.cost_price,
	s.total_amount - p.cost_price * s.quantity AS estimated_profit
FROM sales AS s
JOIN products AS p ON p.product_id = s.product_id
JOIN stores AS st ON st.store_id = s.store_id;
--       JOIN stores st ON ...


-- -----------------------------------------------------------------------------
-- Query 2: Total revenue and units sold by store
-- KPIs: total_sales, total_units
-- Uses: GROUP BY
-- -----------------------------------------------------------------------------
-- TODO: Your query here
SELECT
	st.store_id,
	st.store_location,
	SUM(s.total_amount) AS total_sales,
	SUM(s.quantity) AS total_units
FROM sales AS s
JOIN stores AS st ON st.store_id = s.store_id
GROUP BY st.store_id, st.store_location
ORDER BY total_sales DESC;


-- -----------------------------------------------------------------------------
-- Query 3: Revenue and profit by product category
-- KPIs: revenue, estimated_profit (total_amount - cost_price * quantity)
-- Uses: GROUP BY category
-- -----------------------------------------------------------------------------
-- TODO: Your query here
SELECT
	p.category,
	SUM(s.total_amount) AS revenue,
	SUM(s.total_amount - p.cost_price * s.quantity) AS estimated_profit
FROM sales AS s
JOIN products AS p ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY revenue DESC;


-- -----------------------------------------------------------------------------
-- Query 4: Slow movers — products with low total quantity sold
-- Uses: GROUP BY product, HAVING SUM(quantity) < [your threshold]
-- -----------------------------------------------------------------------------
-- TODO: Your query here
-- Example threshold: HAVING SUM(s.quantity) < 5
SELECT
	p.product_id,
	p.product_name,
	p.category,
	SUM(s.quantity) AS total_units,
	SUM(s.total_amount) AS total_revenue
FROM sales AS s
JOIN products AS p ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name, p.category
HAVING SUM(s.quantity) < 8
ORDER BY total_units ASC;


-- -----------------------------------------------------------------------------
-- Query 5: (Optional) Average order value by store
-- KPI: AVG(total_amount) — adjust if you define AOV differently
-- Uses: GROUP BY, HAVING if filtering small sample stores
-- -----------------------------------------------------------------------------
-- TODO: Your query here
SELECT
	st.store_id,
	st.store_location,
	AVG(s.total_amount) AS average_order_value,
	COUNT(DISTINCT s.sale_id) AS order_count
FROM sales AS s
JOIN stores AS st ON st.store_id = s.store_id
GROUP BY st.store_id, st.store_location
HAVING COUNT(DISTINCT s.sale_id) > 0
ORDER BY average_order_value DESC;


-- =============================================================================
-- SQLite quick test (optional, from project root):
--   sqlite3 retail.db
--   .mode csv
--   .import data/products.csv products
--   .import data/stores.csv stores
--   .import data/sales.csv sales
--   .read templates/queries_template.sql
-- =============================================================================
