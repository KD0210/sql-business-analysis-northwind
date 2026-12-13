-- Map each supplier to a region from their country
WITH supplier_regions AS (
  SELECT
    s.supplier_id,
    CASE
      WHEN s.country IN ('USA','Canada','Mexico','Brazil','Argentina','Chile','Venezuela','Peru','Colombia')
        THEN 'America'
      WHEN s.country IN ('UK','United Kingdom','France','Germany','Italy','Spain','Portugal','Sweden','Norway',
                         'Denmark','Finland','Poland','Netherlands','Belgium','Switzerland','Austria','Ireland')
        THEN 'Europe'
      WHEN s.country IN ('Australia','New Zealand','Japan','China','Singapore','Hong Kong','Taiwan','South Korea',
                         'Thailand','Malaysia','Philippines','India','Indonesia','Vietnam')
        THEN 'Asia-Pacific'
      ELSE 'Asia-Pacific'   -- default bucket
    END AS supplier_region
  FROM suppliers s
)
SELECT
  sr.supplier_region,
  c.category_name,
  SUM(p.unit_in_stock)  AS total_units_in_stock,
  SUM(p.unit_on_order)  AS total_units_on_order,
  SUM(p.reorder_level)  AS total_reorder_level
FROM products p
JOIN categories c        ON c.category_id = p.category_id
JOIN supplier_regions sr ON sr.supplier_id = p.supplier_id
GROUP BY sr.supplier_region, c.category_name
ORDER BY c.category_name ASC, sr.supplier_region ASC, total_reorder_level ASC;
