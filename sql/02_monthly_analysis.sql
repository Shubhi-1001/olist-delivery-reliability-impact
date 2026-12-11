WITH o AS (
    SELECT ord.order_id,
           YEAR(ord.order_delivered_customer_date) AS yr,
           DATEDIFF(day, ord.order_estimated_delivery_date, ord.order_delivered_customer_date) AS delay_days,
           DATEDIFF(day, MAX(i.shipping_limit_date), ord.order_delivered_carrier_date)         AS handover_delay_days
    FROM orders ord
    JOIN order_items i ON i.order_id = ord.order_id
    WHERE ord.order_status = 'delivered'
      AND ord.order_delivered_carrier_date  IS NOT NULL
      AND ord.order_delivered_customer_date IS NOT NULL
      AND ord.order_estimated_delivery_date IS NOT NULL
      AND ord.order_delivered_customer_date >= '2017-01-01'
      AND ord.order_delivered_customer_date <  '2018-09-01'
    GROUP BY ord.order_id, ord.order_delivered_customer_date,
             ord.order_estimated_delivery_date, ord.order_delivered_carrier_date
),
lab AS (
    SELECT yr,
           CASE WHEN delay_days BETWEEN 1 AND 7  THEN '1-7 days late'
                WHEN delay_days BETWEEN 8 AND 30 THEN '8-30 days late'
                ELSE 'over 30 days late' END AS severity,
           CASE WHEN handover_delay_days > 0 THEN 'Seller handed over late'
                ELSE 'Seller on time (carrier or promise)' END AS cause
    FROM o
    WHERE delay_days > 0
)
SELECT yr, severity, cause,
       COUNT(*) AS late_orders,
       1.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY yr, severity) AS share_within_severity
FROM lab
GROUP BY yr, severity, cause
ORDER BY yr, severity, cause;