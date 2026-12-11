DECLARE @follow_days INT  = 180;
DECLARE @first_from  DATE = '2017-01-01';

IF OBJECT_ID('tempdb..#ord') IS NOT NULL DROP TABLE #ord;
IF OBJECT_ID('tempdb..#fo')  IS NOT NULL DROP TABLE #fo;

SELECT c.customer_unique_id, o.order_id, o.order_status,
       o.order_purchase_timestamp      AS purchased,
       o.order_delivered_customer_date AS delivered,
       o.order_estimated_delivery_date AS estimated,
       ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                          ORDER BY o.order_purchase_timestamp, o.order_id) AS rn
INTO #ord
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id;

-- first orders, with a repeat flag that does not depend on any end date
SELECT f.customer_unique_id, f.delivered,
       DATEDIFF(day, f.estimated, f.delivered) AS dd,
       CASE WHEN EXISTS (SELECT 1 FROM #ord x
                         WHERE x.customer_unique_id = f.customer_unique_id
                           AND x.rn > 1
                           AND x.order_status NOT IN ('canceled', 'unavailable')
                           AND x.purchased >= f.delivered
                           AND x.purchased <  DATEADD(day, @follow_days, f.delivered))
            THEN 1 ELSE 0 END AS repeated
INTO #fo
FROM #ord f
WHERE f.rn = 1 AND f.order_status = 'delivered'
  AND f.delivered IS NOT NULL AND f.estimated IS NOT NULL
  AND f.delivered >= @first_from;

-- 1) the same code under different data end dates (edit the list as needed)
SELECT v.cutoff,
       COUNT(*) AS customers, SUM(repeated) AS repeaters,
       1.0 * SUM(repeated) / COUNT(*) AS repeat_rate
FROM #fo
CROSS JOIN (VALUES (CAST('2018-08-01' AS DATETIME)),
                   (CAST('2018-08-29' AS DATETIME)),
                   (CAST('2018-10-17' AS DATETIME))) AS v(cutoff)
WHERE DATEADD(day, @follow_days, delivered) <= v.cutoff
GROUP BY v.cutoff
ORDER BY v.cutoff;

-- 2) repeat rate by month of first delivery (eligible under the Aug 29 cutoff)
SELECT FORMAT(delivered, 'yyyy-MM') AS first_delivery_month,
       COUNT(*) AS customers, SUM(repeated) AS repeaters,
       1.0 * SUM(repeated) / COUNT(*) AS repeat_rate
FROM #fo
WHERE DATEADD(day, @follow_days, delivered) <= '2018-08-29'
GROUP BY FORMAT(delivered, 'yyyy-MM')
ORDER BY first_delivery_month;

-- 3) lifetime benchmark: share of all customers with more than one order
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN n > 1 THEN 1 ELSE 0 END) AS multi_order_customers,
       1.0 * SUM(CASE WHEN n > 1 THEN 1 ELSE 0 END) / COUNT(*) AS lifetime_repeat_rate
FROM (SELECT customer_unique_id, COUNT(*) AS n FROM #ord GROUP BY customer_unique_id) t;