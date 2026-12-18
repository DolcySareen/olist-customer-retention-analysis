-- 1. Monthly revenue, orders, customers, AOV (full months only)
SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS month,
       ROUND(SUM(item_revenue)) AS revenue,
       COUNT(*) AS orders,
       COUNT(DISTINCT customer_unique_id) AS customers,
       ROUND(AVG(item_revenue), 2) AS aov
FROM order_facts
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- 2. Revenue concentration by customer decile
WITH cust AS (
  SELECT customer_unique_id, SUM(item_revenue) AS rev
  FROM order_facts GROUP BY 1
),
ranked AS (
  SELECT *, NTILE(10) OVER (ORDER BY rev DESC) AS decile FROM cust
)
SELECT decile,
       COUNT(*) AS customers,
       ROUND(SUM(rev)) AS revenue,
       ROUND(100 * SUM(rev) / SUM(SUM(rev)) OVER (), 1) AS pct_of_total
FROM ranked GROUP BY 1 ORDER BY 1;

-- 3. Overall repeat rate
SELECT COUNT(*) AS customers,
       COUNT(*) FILTER (WHERE orders >= 2) AS repeat_customers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders >= 2) / COUNT(*), 2) AS repeat_rate_pct
FROM (SELECT customer_unique_id, COUNT(*) AS orders FROM order_facts GROUP BY 1) t;
