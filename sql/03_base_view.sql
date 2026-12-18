-- One row per order. Revenue = item price, excluding freight.
-- Excludes canceled and unavailable orders. Customers identified by customer_unique_id.
CREATE OR REPLACE VIEW order_facts AS
SELECT
  o.order_id,
  c.customer_unique_id,
  c.customer_state,
  o.order_status,
  o.order_purchase_timestamp,
  o.order_delivered_customer_date,
  o.order_estimated_delivery_date,
  SUM(i.price)         AS item_revenue,
  SUM(i.freight_value) AS freight
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_items i ON i.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY o.order_id, c.customer_unique_id, c.customer_state, o.order_status,
         o.order_purchase_timestamp, o.order_delivered_customer_date,
         o.order_estimated_delivery_date;
