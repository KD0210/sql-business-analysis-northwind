WITH lines AS (
  SELECT
    c.category_name,
    CASE
      WHEN od.unit_price < 20 THEN '1. Below $20'
      WHEN od.unit_price BETWEEN 20 AND 50 THEN '2. $20 - $50'
      ELSE '3. Over $50'
    END AS price_range,
    (od.unit_price * od.quantity * (1 - od.discount)) AS line_amount,
    od.order_id
  FROM order_details od
  JOIN products   p ON p.product_id  = od.product_id
  JOIN categories c ON c.category_id = p.category_id
)
SELECT
  lines.category_name,
  lines.price_range,
  ROUND(SUM(lines.line_amount))::int AS total_amount,   -- integer, discount applied
  COUNT(DISTINCT lines.order_id)     AS order_volume    -- number of orders containing the category
FROM lines
GROUP BY lines.category_name, lines.price_range
ORDER BY lines.category_name ASC, lines.price_range ASC;
