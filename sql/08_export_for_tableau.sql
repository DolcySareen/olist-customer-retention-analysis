\copy (SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS month, ROUND(SUM(item_revenue)) AS revenue, COUNT(*) AS orders, COUNT(DISTINCT customer_unique_id) AS customers, ROUND(AVG(item_revenue),2) AS aov FROM order_facts WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01' GROUP BY 1 ORDER BY 1) TO 'tableau/data/monthly_revenue.csv' CSV HEADER

\copy (WITH cust AS (SELECT customer_unique_id, SUM(item_revenue) AS rev FROM order_facts GROUP BY 1), ranked AS (SELECT *, NTILE(10) OVER (ORDER BY rev DESC) AS decile FROM cust) SELECT decile, COUNT(*) AS customers, ROUND(SUM(rev)) AS revenue, ROUND(100 * SUM(rev) / SUM(SUM(rev)) OVER (), 1) AS pct_of_total FROM ranked GROUP BY 1 ORDER BY 1) TO 'tableau/data/revenue_deciles.csv' CSV HEADER

\copy (SELECT cohort_month, month_number, customers, retention_pct FROM cohort_retention WHERE month_number <= 12 ORDER BY 1, 2) TO 'tableau/data/cohort_retention.csv' CSV HEADER

\copy (SELECT segment, COUNT(*) AS customers, ROUND(SUM(monetary)) AS revenue, ROUND(AVG(monetary),2) AS avg_spend, ROUND(AVG(recency_days)) AS avg_recency_days FROM rfm GROUP BY 1 ORDER BY revenue DESC) TO 'tableau/data/rfm_segments.csv' CSV HEADER

\copy (SELECT CASE WHEN days_late <= -7 THEN '1. 7+ days early' WHEN days_late <= 0 THEN '2. On time / slightly early' WHEN days_late <= 3 THEN '3. 1-3 days late' WHEN days_late <= 7 THEN '4. 4-7 days late' ELSE '5. 8+ days late' END AS bucket, COUNT(*) AS orders, ROUND(AVG(review_score),2) AS avg_score, ROUND(100.0 * AVG((review_score <= 2)::int),1) AS pct_bad_reviews FROM delivery_reviews GROUP BY 1 ORDER BY 1) TO 'tableau/data/delivery_buckets.csv' CSV HEADER

\copy (SELECT customer_state, COUNT(*) AS orders, ROUND(100.0 * AVG((days_late > 0)::int),1) AS pct_late, ROUND(AVG(review_score),2) AS avg_score FROM delivery_reviews GROUP BY 1 HAVING COUNT(*) >= 500 ORDER BY pct_late DESC) TO 'tableau/data/state_delivery.csv' CSV HEADER
