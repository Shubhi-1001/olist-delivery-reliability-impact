/* Like-for-like: same delivery months in 2017 vs 2018 */
DECLARE @m1 INT = 1;   -- first month of the window
DECLARE @m2 INT = 8;   -- last month of the window
DECLARE @z  FLOAT = 1.96;  -- 95% confidence

WITH d AS (
    SELECT YEAR(order_delivered_customer_date) AS yr,
           DATEDIFF(day, order_estimated_delivery_date, order_delivered_customer_date) AS delay_days
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
      AND YEAR(order_delivered_customer_date) IN (2017, 2018)
      AND MONTH(order_delivered_customer_date) BETWEEN @m1 AND @m2
),
late_stats AS (
    SELECT DISTINCT
           yr,
           COUNT(*) OVER (PARTITION BY yr) AS late_orders,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delay_days) OVER (PARTITION BY yr) AS median_delay,
           PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY delay_days) OVER (PARTITION BY yr) AS p90_delay,
           AVG(1.0 * delay_days) OVER (PARTITION BY yr) AS avg_delay,
           AVG(CASE WHEN delay_days > 30 THEN 1.0 ELSE 0 END) OVER (PARTITION BY yr) AS share_over_30_days
    FROM d
    WHERE delay_days > 0
),
tot AS (
    SELECT yr, COUNT(*) AS delivered_orders
    FROM d
    GROUP BY yr
),
j AS (
    SELECT l.yr, t.delivered_orders, l.late_orders,
           1.0 * l.late_orders / t.delivered_orders AS p,
           CAST(t.delivered_orders AS FLOAT) AS n,
           l.median_delay, l.p90_delay, l.avg_delay, l.share_over_30_days
    FROM late_stats l
    JOIN tot t ON t.yr = l.yr
)
SELECT yr,
       delivered_orders,
       late_orders,
       p AS late_rate,
       -- Wilson 95% interval for the late rate
       ((p + @z*@z/(2*n)) - @z*SQRT(p*(1-p)/n + @z*@z/(4*n*n))) / (1 + @z*@z/n) AS late_rate_lower,
       ((p + @z*@z/(2*n)) + @z*SQRT(p*(1-p)/n + @z*@z/(4*n*n))) / (1 + @z*@z/n) AS late_rate_upper,
       median_delay,
       p90_delay,
       avg_delay,
       share_over_30_days
FROM j
ORDER BY yr;