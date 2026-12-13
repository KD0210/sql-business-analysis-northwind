SELECT 
    DATE_TRUNC('month', o.order_date)::date AS year_month,
    COUNT(o.order_id) AS total_orders,
    SUM(o.freight)::int AS total_freight
FROM orders o
WHERE o.order_date BETWEEN '1997-01-01' AND '1998-12-31'
GROUP BY DATE_TRUNC('month', o.order_date)
HAVING COUNT(o.order_id) > 35
ORDER BY total_freight DESC;
