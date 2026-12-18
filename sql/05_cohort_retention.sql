-- Cohorts: first order month, Jan 2017 to Aug 2018 (2016 too small, Sep+ 2018 incomplete)
CREATE OR REPLACE VIEW cohort_retention AS
WITH first_orders AS (
  SELECT customer_unique_id,
         DATE_TRUNC('month', MIN(order_purchase_timestamp))::date AS cohort_month
  FROM order_facts
  GROUP BY 1
),
activity AS (
  SELECT DISTINCT customer_unique_id,
         DATE_TRUNC('month', order_purchase_timestamp)::date AS active_month
  FROM order_facts
  WHERE order_purchase_timestamp < '2018-09-01'
),
cohort_counts AS (
  SELECT f.cohort_month,
         (EXTRACT(YEAR FROM a.active_month) * 12 + EXTRACT(MONTH FROM a.active_month)
        - EXTRACT(YEAR FROM f.cohort_month) * 12 - EXTRACT(MONTH FROM f.cohort_month))::int AS month_number,
         COUNT(DISTINCT a.customer_unique_id) AS customers
  FROM first_orders f
  JOIN activity a USING (customer_unique_id)
  WHERE f.cohort_month BETWEEN '2017-01-01' AND '2018-08-01'
  GROUP BY 1, 2
)
SELECT cohort_month, month_number, customers,
       ROUND(100.0 * customers /
         FIRST_VALUE(customers) OVER (PARTITION BY cohort_month ORDER BY month_number), 2) AS retention_pct
FROM cohort_counts;

-- Heatmap data
SELECT * FROM cohort_retention ORDER BY cohort_month, month_number;

-- Average retention by month since first order (only cohorts old enough to reach that month)
WITH sizes AS (
  SELECT cohort_month, customers AS cohort_size
  FROM cohort_retention WHERE month_number = 0
)
SELECT n AS months_after_first_order,
       ROUND(100.0 * SUM(COALESCE(c.customers, 0)) / SUM(s.cohort_size), 2) AS avg_retention_pct
FROM generate_series(1, 12) n
JOIN sizes s ON s.cohort_month <= DATE '2018-08-01' - make_interval(months => n)
LEFT JOIN cohort_retention c ON c.cohort_month = s.cohort_month AND c.month_number = n
GROUP BY n ORDER BY n;
