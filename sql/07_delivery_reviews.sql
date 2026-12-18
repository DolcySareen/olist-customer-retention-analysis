-- One row per delivered order with the latest review. days_late > 0 means late.
-- Window: Jan 2017 to Aug 2018.
CREATE OR REPLACE VIEW delivery_reviews AS
WITH rev AS (
  SELECT DISTINCT ON (order_id) order_id, review_score
  FROM order_reviews
  ORDER BY order_id, review_answer_timestamp DESC
)
SELECT f.order_id,
       f.customer_unique_id,
       f.customer_state,
       f.order_purchase_timestamp,
       (f.order_delivered_customer_date::date - f.order_estimated_delivery_date::date) AS days_late,
       r.review_score
FROM order_facts f
JOIN rev r USING (order_id)
WHERE f.order_status = 'delivered'
  AND f.order_delivered_customer_date IS NOT NULL
  AND f.order_purchase_timestamp >= '2017-01-01'
  AND f.order_purchase_timestamp <  '2018-09-01';

-- 1. Review score by lateness bucket
SELECT CASE
         WHEN days_late <= -7 THEN '1. 7+ days early'
         WHEN days_late <= 0  THEN '2. On time / slightly early'
         WHEN days_late <= 3  THEN '3. 1-3 days late'
         WHEN days_late <= 7  THEN '4. 4-7 days late'
         ELSE '5. 8+ days late'
       END AS bucket,
       COUNT(*) AS orders,
       ROUND(AVG(review_score), 2) AS avg_score,
       ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS pct_bad_reviews
FROM delivery_reviews
GROUP BY 1 ORDER BY 1;

-- 2. By state (states with 500+ delivered orders)
SELECT customer_state,
       COUNT(*) AS orders,
       ROUND(100.0 * AVG((days_late > 0)::int), 1) AS pct_late,
       ROUND(AVG(review_score), 2) AS avg_score
FROM delivery_reviews
GROUP BY 1 HAVING COUNT(*) >= 500
ORDER BY pct_late DESC;

-- 3. Does a late first order reduce repeat purchase?
WITH first_order AS (
  SELECT DISTINCT ON (customer_unique_id) customer_unique_id, order_id
  FROM order_facts
  ORDER BY customer_unique_id, order_purchase_timestamp
),
order_counts AS (
  SELECT customer_unique_id, COUNT(*) AS n_orders
  FROM order_facts GROUP BY 1
)
SELECT CASE WHEN d.days_late > 0 THEN 'First order late' ELSE 'First order on time or early' END AS first_order,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG((oc.n_orders >= 2)::int), 2) AS repeat_rate_pct
FROM first_order fo
JOIN delivery_reviews d ON d.order_id = fo.order_id
JOIN order_counts oc ON oc.customer_unique_id = fo.customer_unique_id
GROUP BY 1;

-- 4. Repeat rate by the review score on the first order
WITH first_order AS (
  SELECT DISTINCT ON (customer_unique_id) customer_unique_id, order_id
  FROM order_facts
  ORDER BY customer_unique_id, order_purchase_timestamp
),
order_counts AS (
  SELECT customer_unique_id, COUNT(*) AS n_orders
  FROM order_facts GROUP BY 1
)
SELECT d.review_score,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG((oc.n_orders >= 2)::int), 2) AS repeat_rate_pct
FROM first_order fo
JOIN delivery_reviews d ON d.order_id = fo.order_id
JOIN order_counts oc ON oc.customer_unique_id = fo.customer_unique_id
GROUP BY 1 ORDER BY 1;
