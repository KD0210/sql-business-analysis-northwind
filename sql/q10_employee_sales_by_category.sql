WITH lines AS (
  SELECT
    c.category_name,
    e.employee_id,
    (e.first_name || ' ' || e.last_name) AS full_name,
    (od.unit_price * od.quantity * (1 - od.discount))::numeric AS amt_incl_disc
  FROM orders o
  JOIN order_details od ON od.order_id = o.order_id
  JOIN products p       ON p.product_id = od.product_id
  JOIN categories c     ON c.category_id = p.category_id
  JOIN employees e      ON e.employee_id = o.employee_id
),
cat_emp AS (
  SELECT
    category_name,
    full_name,
    employee_id,
    ROUND(SUM(amt_incl_disc), 2) AS total_sales_incl_discount
  FROM lines
  GROUP BY category_name, full_name, employee_id
),
with_totals AS (
  SELECT
    ce.*,
    SUM(ce.total_sales_incl_discount) OVER (PARTITION BY ce.employee_id)  AS emp_total_all_cats,
    SUM(ce.total_sales_incl_discount) OVER ()                               AS grand_total_all_emps
  FROM cat_emp ce
)
SELECT
  category_name,
  full_name,
  total_sales_incl_discount,
  -- share of this category within the employee's own total (0..1, 5 decimals)
  ROUND( (total_sales_incl_discount / NULLIF(emp_total_all_cats, 0))::numeric, 5 ) AS pct_of_employee_total,
  -- share of this row vs all employees’ grand total (0..1, 5 decimals)
  ROUND( (total_sales_incl_discount / NULLIF(grand_total_all_emps, 0))::numeric, 5 ) AS pct_of_all_employees_total
FROM with_totals
ORDER BY category_name ASC, total_sales_incl_discount DESC;
