CREATE OR REPLACE VIEW rfm AS
WITH snap AS (
  SELECT MAX(order_purchase_timestamp)::date + 1 AS d FROM order_facts
),
base AS (
  SELECT customer_unique_id,
         (SELECT d FROM snap) - MAX(order_purchase_timestamp)::date AS recency_days,
         COUNT(*) AS frequency,
         SUM(item_revenue) AS monetary
  FROM order_facts GROUP BY 1
),
scored AS (
  SELECT *,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r,  -- 5 = most recent
    CASE WHEN frequency >= 3 THEN 3 WHEN frequency = 2 THEN 2 ELSE 1 END AS f,
    NTILE(5) OVER (ORDER BY monetary) AS m            -- 5 = highest spend
  FROM base
)
SELECT *,
  CASE
    WHEN f >= 2 AND r >= 4 THEN 'Champions / Loyal'
    WHEN f >= 2            THEN 'Repeat, at risk'
    WHEN r >= 4 AND m >= 4 THEN 'New big spenders'
    WHEN r >= 4            THEN 'Recent one-timers'
    WHEN m >= 4            THEN 'Lapsed big spenders'
    ELSE 'Lapsed low value'
  END AS segment
FROM scored;

-- Segment summary
SELECT segment,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_customers,
       ROUND(SUM(monetary)) AS revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_revenue,
       ROUND(AVG(monetary), 2) AS avg_spend,
       ROUND(AVG(recency_days)) AS avg_recency_days
FROM rfm
GROUP BY 1 ORDER BY revenue DESC;
