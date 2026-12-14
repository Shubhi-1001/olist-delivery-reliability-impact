WITH d AS (
    SELECT YEAR(order_delivered_customer_date)  AS yr,
           MONTH(order_delivered_customer_date) AS mth,
           DATEDIFF(day, order_estimated_delivery_date, order_delivered_customer_date) AS delay_days
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
      AND order_delivered_customer_date >= '2017-01-01'
      AND order_delivered_customer_date <  '2018-09-01'
),
scoped AS (
    SELECT yr, delay_days, 'all months' AS scope FROM d
    UNION ALL
    SELECT yr, delay_days, 'excluding Sep 2017' FROM d WHERE NOT (yr = 2017 AND mth = 9)
),
late_stats AS (
    SELECT DISTINCT
           scope, yr,
           COUNT(*) OVER (PARTITION BY scope, yr) AS late_orders,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delay_days) OVER (PARTITION BY scope, yr) AS median_delay,
           PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY delay_days) OVER (PARTITION BY scope, yr) AS p90_delay,
           AVG(1.0 * delay_days) OVER (PARTITION BY scope, yr) AS avg_delay,
           AVG(CASE WHEN delay_days > 30 THEN 1.0 ELSE 0 END) OVER (PARTITION BY scope, yr) AS share_over_30_days
    FROM scoped
    WHERE delay_days > 0
),
tot AS (
    SELECT scope, yr, COUNT(*) AS delivered_orders
    FROM scoped
    GROUP BY scope, yr
)
SELECT l.scope, l.yr, t.delivered_orders, l.late_orders,
       1.0 * l.late_orders / t.delivered_orders AS late_rate,
       l.median_delay, l.p90_delay, l.avg_delay, l.share_over_30_days
FROM late_stats l
JOIN tot t ON t.scope = l.scope AND t.yr = l.yr
ORDER BY l.scope, l.yr;



-- build the cluster once
SELECT o.order_id,
       o.order_purchase_timestamp,
       c.customer_state,
       DATEDIFF(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) AS delay_days
INTO #sep17_cluster
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date >= '2017-09-01'
  AND o.order_delivered_customer_date <  '2017-10-01'
  AND DATEDIFF(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) > 30;

-- A) when were these orders purchased?
SELECT FORMAT(order_purchase_timestamp, 'yyyy-MM') AS purchase_month, COUNT(*) AS orders
FROM #sep17_clusterr
GROUP BY FORMAT(order_purchase_timestamp, 'yyyy-MM')
ORDER BY purchase_month;

-- B) by customer state, against all Sept 2017 deliveries
WITH base AS (
    SELECT c.customer_state, COUNT(*) AS all_orders
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date >= '2017-09-01'
      AND o.order_delivered_customer_date <  '2017-10-01'
    GROUP BY c.customer_state
)
SELECT k.customer_state,
       COUNT(*) AS cluster_orders,
       b.all_orders,
       1.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS cluster_share,
       1.0 * b.all_orders / SUM(b.all_orders) OVER () AS volume_share
FROM #sep17_cluster k
JOIN base b ON b.customer_state = k.customer_state
GROUP BY k.customer_state, b.all_orders
ORDER BY cluster_orders DESC;

-- C) top sellers in the cluster
SELECT TOP 10 i.seller_id, COUNT(DISTINCT k.order_id) AS cluster_orders
FROM #sep17_cluster k
JOIN order_items i ON i.order_id = k.order_id
GROUP BY i.seller_id
ORDER BY cluster_orders DESC;

-- D) top product categories in the cluster
SELECT TOP 10 COALESCE(t.column2, p.product_category_name) AS category,
       COUNT(DISTINCT k.order_id) AS cluster_orders
FROM #sep17_cluster k
JOIN order_items i ON i.order_id = k.order_id
JOIN products p ON p.product_id = i.product_id
LEFT JOIN product_category_name_translation t ON t.column1 = p.product_category_name
GROUP BY COALESCE(t.column2, p.product_category_name)
ORDER BY cluster_orders DESC;



