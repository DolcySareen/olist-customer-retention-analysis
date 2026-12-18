-- 1. Order status mix
SELECT order_status, COUNT(*) FROM orders GROUP BY 1 ORDER BY 2 DESC;

-- 2. Date range
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order FROM orders;

-- 3. Orders per month (spot sparse or partial months)
SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS month, COUNT(*) AS orders
FROM orders GROUP BY 1 ORDER BY 1;

-- 4. customer_id vs customer_unique_id
SELECT COUNT(DISTINCT customer_id) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_customers FROM customers;

-- 5. Orders with more than one review
SELECT COUNT(*) AS orders_with_multiple_reviews FROM (
  SELECT order_id FROM order_reviews GROUP BY 1 HAVING COUNT(*) > 1
) t;

-- 6. Delivered orders missing a delivery date
SELECT COUNT(*) AS delivered_missing_date FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL;

-- 7. Orders with no items
SELECT COUNT(*) AS orders_without_items FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_id = o.order_id);

-- 8. Orders with multiple payment rows
SELECT COUNT(*) AS orders_with_multiple_payments FROM (
  SELECT order_id FROM order_payments GROUP BY 1 HAVING COUNT(*) > 1
) t;
