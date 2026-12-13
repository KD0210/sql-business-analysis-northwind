# SQL Business Analysis: Northwind Traders (PostgreSQL)

Ten business questions from four stakeholder teams (**Product, Logistics, HR and Sales**), answered with **PostgreSQL** queries and turned into plain-English recommendations.

> Individual project, UTS 94692 Data Science Practice (Spring 2025), graded High Distinction (85/100).

![Employee sales and discount rates](images/q09_employee_sales.png)

---

## The data

**Northwind Traders** is a classic relational database for a food import/export company. It has 13 tables covering products, categories, orders, order lines, customers, suppliers, shippers, employees and territories. Discounts are stored as fractions (0.15 = 15%), dates as PostgreSQL `DATE`, and money as numeric values.

## SQL techniques used

| Technique | Where |
|---|---|
| Multi-table `JOIN`s (up to 5 tables) | Q6, Q9, Q10 |
| **Self-join** (employees ↔ their managers) | Q3 |
| **CTEs** (`WITH`), chained in several steps | Q5–Q10 |
| **Window functions** (`SUM() OVER (PARTITION BY …)`) for share-of-total | Q10 |
| **`PERCENTILE_CONT`** for medians | Q8 |
| `CASE` bucketing (price bands, regions, above/below benchmark) | Q6, Q7, Q8 |
| Date logic: `AGE`, `DATE_PART`, `DATE_TRUNC`, `EXTRACT`, date arithmetic | Q2, Q3, Q4 |
| `GROUP BY … HAVING` filters | Q2, Q4 |
| Safe division with `NULLIF`, rounding and type casting | Q5, Q9, Q10 |

## Questions and findings

| # | Team | Question | Key finding |
|---|---|---|---|
| 1 | Product | Which active products are priced $20–$50? | 27 products: 13 at $20–30, 10 at $30–40 and only 4 at $40–50, so the mid-range leans towards affordability. |
| 2 | Logistics | Which countries had slow shipping in 1998? | **Sweden averaged 13.3 days** and France 9.4. The **USA**, with the most orders (39), still waited 7.9 days. |
| 3 | HR | Age at hire and reporting lines | Most staff were hired in their late 20s to mid-30s. Sales staff report to the VP Sales or the Sales Manager. |
| 4 | Logistics | Peak months for orders and freight (1997–98) | **March–April 1998** peaked at 73–74 orders a month. Freight generally tracked volume. |
| 5 | Pricing | Price increases outside the 20–30% policy | 3 anomalies: Genen Shouyu **+5%**, Singaporean Hokkien Fried Mee **+43%**, Queso Cabrales **+50%**. |
| 6 | Pricing | Revenue by category and price band | **Beverages over $50 earned $141k from only 24 orders**. Dairy is strongest in the $20–50 band ($159k). |
| 7 | Logistics | Supplier stock by region and category | European suppliers hold the most stock (1,768 units vs 951 for America). **Asia-Pacific Beverages** is the biggest risk: its reorder level is higher than stock plus incoming orders. |
| 8 | Pricing | Each product vs its category average and median | Most products sit near their benchmarks. A few outliers (for example Côte de Blaye at $263.50) skew category averages, which is why the median was added. |
| 9 | Sales | Employee KPIs | **Margaret Peacock leads with $233k.** **Robert King gives 11.8% in discounts**, almost double the team norm, which is a margin risk. |
| 10 | Sales | Employee contribution by category | Beverages and Dairy drive the most sales. Some reps specialise while others sell evenly across categories. |

![Shipping delays by country](images/q02_shipping_delays.png)

![Revenue by category and price band](images/q06_category_price_bands.png)

## Example: Q10, share of sales with window functions

```sql
WITH cat_emp AS (
  SELECT category_name, full_name, employee_id,
         ROUND(SUM(amt_incl_disc), 2) AS total_sales_incl_discount
  FROM lines
  GROUP BY category_name, full_name, employee_id
),
with_totals AS (
  SELECT ce.*,
         SUM(ce.total_sales_incl_discount) OVER (PARTITION BY ce.employee_id) AS emp_total_all_cats,
         SUM(ce.total_sales_incl_discount) OVER ()                            AS grand_total_all_emps
  FROM cat_emp ce
)
SELECT category_name, full_name, total_sales_incl_discount,
       ROUND(total_sales_incl_discount / NULLIF(emp_total_all_cats, 0), 5)   AS pct_of_employee_total,
       ROUND(total_sales_incl_discount / NULLIF(grand_total_all_emps, 0), 5) AS pct_of_all_employees_total
FROM with_totals
ORDER BY category_name, total_sales_incl_discount DESC;
```

Full query: [`sql/q10_employee_sales_by_category.sql`](sql/q10_employee_sales_by_category.sql)

## Repository structure

```
sql/        one query file per business question (q01 … q10)
results/    the output of each query, exported as CSV
scripts/    make_charts.py rebuilds the README charts from results/
images/     charts
```

## Reproduce

1. Create a PostgreSQL database and load the Northwind schema and data. I used the course-provided `northwind.postgre.sql`, run in **DBeaver**. Public versions of Northwind exist too, but some name stock columns slightly differently (for example `units_in_stock`).
2. Run any file in `sql/`.
3. Optionally, run `python scripts/make_charts.py` (needs pandas and matplotlib) to rebuild the charts.

## Tech stack

PostgreSQL · SQL (CTEs, window functions, percentiles) · DBeaver · Python (pandas, Matplotlib) for charts
