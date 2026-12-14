DECLARE @m1 INT = 1;    -- first delivery month in the window
DECLARE @m2 INT = 8;    -- last delivery month in the window

IF OBJECT_ID('tempdb..#c') IS NOT NULL DROP TABLE #c;

-- one row per delivered order, labelled by cause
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
      AND YEAR(ord.order_delivered_customer_date) IN (2017, 2018)
      AND MONTH(ord.order_delivered_customer_date) BETWEEN @m1 AND @m2
    GROUP BY ord.order_id, ord.order_delivered_customer_date,
             ord.order_estimated_delivery_date, ord.order_delivered_carrier_date
)
SELECT yr, delay_days,
       CASE WHEN delay_days > 0 AND handover_delay_days > 0 THEN '1 Late: seller handover late'
            WHEN delay_days > 0                             THEN '2 Late: seller on time (carrier or promise)'
            WHEN handover_delay_days > 0                    THEN '3 On time despite late handover'
            ELSE                                                 '4 On time, handover on time'
       END AS cause
INTO #c
FROM o;

-- A) breakdown per year
SELECT yr, cause,
       COUNT(*) AS orders,
       1.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY yr) AS share_of_delivered,
       CASE WHEN cause LIKE '[12]%'
            THEN 1.0 * COUNT(*) / SUM(CASE WHEN cause LIKE '[12]%' THEN COUNT(*) ELSE 0 END) OVER (PARTITION BY yr)
       END AS share_of_late_orders,
       AVG(CASE WHEN delay_days > 0 THEN 1.0 * delay_days END) AS avg_days_late
FROM #c
GROUP BY yr, cause
ORDER BY yr, cause;

-- B) 2017 vs 2018 side by side, in percentage points of all delivered orders
WITH p AS (
    SELECT cause,
           SUM(CASE WHEN yr = 2017 THEN 1 ELSE 0 END) AS orders_2017,
           SUM(CASE WHEN yr = 2018 THEN 1 ELSE 0 END) AS orders_2018,
           100.0 * SUM(CASE WHEN yr = 2017 THEN 1 ELSE 0 END) / (SELECT COUNT(*) FROM #c WHERE yr = 2017) AS pct_2017,
           100.0 * SUM(CASE WHEN yr = 2018 THEN 1 ELSE 0 END) / (SELECT COUNT(*) FROM #c WHERE yr = 2018) AS pct_2018
    FROM #c
    GROUP BY cause
)
SELECT cause, orders_2017, orders_2018, pct_2017, pct_2018,
       pct_2018 - pct_2017 AS change_in_pct_points
FROM p
ORDER BY cause;