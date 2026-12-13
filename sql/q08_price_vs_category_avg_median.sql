WITH base AS (
  SELECT
    c.category_name,
    p.product_name,
    p.unit_price
  FROM products p
  JOIN categories c ON c.category_id = p.category_id
  WHERE p.discontinued = 0          -- only currently offered products
),
cat_avg AS (
  SELECT
    category_name,
    AVG(unit_price) AS cat_avg
  FROM base
  GROUP BY category_name
),
cat_median AS (
  SELECT
    category_name,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY unit_price) AS cat_median
  FROM base
  GROUP BY category_name
)
SELECT
  b.category_name,
  b.product_name,
  b.unit_price,
  ROUND(a.cat_avg::numeric, 2)    AS category_avg_unit_price,
  ROUND(m.cat_median::numeric, 2) AS category_median_unit_price,
  CASE
    WHEN b.unit_price < a.cat_avg THEN 'Below Average'
    WHEN b.unit_price = a.cat_avg THEN 'Equal Average'
    ELSE 'Over Average'
  END AS vs_average,
  CASE
    WHEN b.unit_price < m.cat_median THEN 'Below Median'
    WHEN b.unit_price = m.cat_median THEN 'Equal Median'
    ELSE 'Over Median'
  END AS vs_median
FROM base b
JOIN cat_avg a    ON a.category_name = b.category_name
JOIN cat_median m ON m.category_name = b.category_name
ORDER BY b.category_name ASC, b.product_name ASC;
