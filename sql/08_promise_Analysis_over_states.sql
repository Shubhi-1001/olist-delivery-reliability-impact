DECLARE @m1 INT = 1;                      -- first delivery month in the window
DECLARE @m2 INT = 8;                      -- last delivery month in the window
DECLARE @only_ontime_handover BIT = 1;    -- 1 = isolate the carrier stage (seller handed over on time)
DECLARE @min_orders INT = 30;             -- minimum orders per state and year

IF OBJECT_ID('tempdb..#r') IS NOT NULL DROP TABLE #r;

WITH o AS (
    SELECT ord.order_id,
           c.customer_state,
           YEAR(ord.order_delivered_customer_date) AS yr,
           -- window the carrier stage was allowed: shipping limit -> estimated delivery
           DATEDIFF(day, MAX(i.shipping_limit_date), ord.order_estimated_delivery_date) AS allowed_window_days,
           -- time the carrier stage actually took: handover -> delivery
           DATEDIFF(day, ord.order_delivered_carrier_date, ord.order_delivered_customer_date) AS transit_days,
           DATEDIFF(day, MAX(i.shipping_limit_date), ord.order_delivered_carrier_date) AS handover_delay_days,
           DATEDIFF(day, ord.order_estimated_delivery_date, ord.order_delivered_customer_date) AS delay_days
    FROM orders ord
    JOIN customers c   ON c.customer_id = ord.customer_id
    JOIN order_items i ON i.order_id = ord.order_id
    WHERE ord.order_status = 'delivered'
      AND ord.order_delivered_carrier_date  IS NOT NULL
      AND ord.order_delivered_customer_date IS NOT NULL
      AND ord.order_estimated_delivery_date IS NOT NULL
      AND YEAR(ord.order_delivered_customer_date) IN (2017, 2018)
      AND MONTH(ord.order_delivered_customer_date) BETWEEN @m1 AND @m2
    GROUP BY ord.order_id, c.customer_state, ord.order_delivered_customer_date,
             ord.order_estimated_delivery_date, ord.order_delivered_carrier_date
),
f AS (
    SELECT * FROM o
    WHERE @only_ontime_handover = 0 OR handover_delay_days <= 0
),
scoped AS (
    SELECT customer_state AS state, yr, allowed_window_days, transit_days, delay_days FROM f
    UNION ALL
    SELECT 'ALL', yr, allowed_window_days, transit_days, delay_days FROM f
),
s AS (
    SELECT DISTINCT
           state, yr,
           COUNT(*) OVER (PARTITION BY state, yr) AS orders,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY allowed_window_days) OVER (PARTITION BY state, yr) AS median_allowed_days,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY transit_days)        OVER (PARTITION BY state, yr) AS median_transit_days,
           AVG(CASE WHEN transit_days > allowed_window_days THEN 1.0 ELSE 0 END) OVER (PARTITION BY state, yr) AS share_transit_over_window,
           AVG(CASE WHEN delay_days > 0 THEN 1.0 ELSE 0 END) OVER (PARTITION BY state, yr) AS late_rate
    FROM scoped
)
SELECT state, yr, orders,
       median_allowed_days,
       median_transit_days,
       median_allowed_days - median_transit_days AS median_cushion_days,
       share_transit_over_window,
       late_rate
INTO #r
FROM s
WHERE orders >= @min_orders;

-- A) state by year (national row first)
SELECT *
FROM #r
ORDER BY CASE WHEN state = 'ALL' THEN 0 ELSE 1 END, state, yr;

-- B) 2017 vs 2018 side by side, biggest cushion loss first
SELECT TOP 13 state,
       MAX(CASE WHEN yr = 2017 THEN orders END)                    AS orders_2017,
       MAX(CASE WHEN yr = 2018 THEN orders END)                    AS orders_2018,
       MAX(CASE WHEN yr = 2017 THEN median_allowed_days END)       AS allowed_2017,
       MAX(CASE WHEN yr = 2018 THEN median_allowed_days END)       AS allowed_2018,
       MAX(CASE WHEN yr = 2017 THEN median_transit_days END)       AS transit_2017,
       MAX(CASE WHEN yr = 2018 THEN median_transit_days END)       AS transit_2018,
       MAX(CASE WHEN yr = 2018 THEN median_cushion_days END)
         - MAX(CASE WHEN yr = 2017 THEN median_cushion_days END)   AS cushion_change_days,
       MAX(CASE WHEN yr = 2017 THEN share_transit_over_window END) AS share_over_2017,
       MAX(CASE WHEN yr = 2018 THEN share_transit_over_window END) AS share_over_2018,
       MAX(CASE WHEN yr = 2018 THEN share_transit_over_window END) -MAX(CASE WHEN yr = 2017 THEN share_transit_over_window END) AS change_in_share_from_17_to_18
FROM #r
GROUP BY state
HAVING COUNT(DISTINCT yr) = 2
ORDER BY cushion_change_days;