--CREATE VIEW seasonal_variation AS
WITH d AS (
    SELECT order_id,
           YEAR(order_delivered_customer_date)  AS yr,
           DATENAME(MONTH,order_delivered_customer_date) AS mth,
           DATEDIFF(day, order_estimated_delivery_date, order_delivered_customer_date) AS delay_days
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
)
SELECT yr, mth,
       COUNT(*) AS total_deliveries,
       COUNT(CASE WHEN delay_days > 0 THEN 1 END) AS late_deliveries,
       1.0 * COUNT(CASE WHEN delay_days > 0 THEN 1 END) / COUNT(*) AS late_rate,
       AVG(CASE WHEN delay_days > 0 THEN 1.0 * delay_days END) AS avg_delay_late
FROM d
GROUP BY yr, mth;