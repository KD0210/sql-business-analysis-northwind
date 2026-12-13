SELECT 
    o.ship_country AS country,
    ROUND(AVG(o.shipped_date - o.order_date), 2) AS avg_days,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
WHERE EXTRACT(YEAR FROM o.order_date) = 1998
GROUP BY o.ship_country
HAVING ROUND(AVG(o.shipped_date - o.order_date), 2) >= 5
   AND COUNT(DISTINCT o.order_id) > 10
ORDER BY country;
