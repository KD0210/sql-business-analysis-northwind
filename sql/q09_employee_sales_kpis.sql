WITH lines AS (
  SELECT
    e.employee_id,
    (e.first_name || ' ' || e.last_name) AS employee_name,
    e.title,
    (od.unit_price * od.quantity)                       AS amt_excl_disc,
    (od.unit_price * od.quantity * od.discount)         AS disc_amt,
    (od.unit_price * od.quantity * (1 - od.discount))   AS amt_incl_disc,
    od.order_id
  FROM orders o
  JOIN employees e      ON e.employee_id = o.employee_id
  JOIN order_details od ON od.order_id   = o.order_id
),
agg AS (
  SELECT
    employee_id, employee_name, title,
    ROUND(SUM(amt_excl_disc)::numeric, 2) AS total_sales_excl_discount,
    COUNT(DISTINCT order_id)               AS total_unique_orders,
    COUNT(*)                               AS total_orders,                    -- order lines
    ROUND(AVG(amt_excl_disc)::numeric, 2)  AS avg_product_amount_excl_discount,
    ROUND(SUM(amt_excl_disc)::numeric / NULLIF(COUNT(DISTINCT order_id),0), 2)
                                           AS avg_order_amount_excl_discount,
    ROUND(SUM(disc_amt)::numeric, 2)       AS total_discount_amount,
    ROUND(SUM(amt_incl_disc)::numeric, 2)  AS total_sales_incl_discount
  FROM lines
  GROUP BY employee_id, employee_name, title
)
SELECT
  employee_name AS full_name,
  title         AS job_title,
  total_sales_excl_discount,
  total_unique_orders,
  total_orders,
  avg_product_amount_excl_discount,
  avg_order_amount_excl_discount,
  total_discount_amount,
  total_sales_incl_discount,
  ROUND(
    CASE WHEN total_sales_excl_discount = 0 THEN 0
         ELSE (total_discount_amount / total_sales_excl_discount) * 100 END
    ::numeric, 2
  ) AS total_discount_percentage
FROM agg
ORDER BY total_sales_incl_discount DESC;
