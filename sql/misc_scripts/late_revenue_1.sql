/* late revenue overall and by state and seller */


DECLARE @start      DATE  = '2017-01-01';
DECLARE @end        DATE  = '2018-09-01';   -- exclusive
DECLARE @min_orders INT   = 30;
DECLARE @z          FLOAT = 1.96;

IF OBJECT_ID('tempdb..#li')  IS NOT NULL DROP TABLE #li;
IF OBJECT_ID('tempdb..#ent') IS NOT NULL DROP TABLE #ent;
IF OBJECT_ID('tempdb..#es')  IS NOT NULL DROP TABLE #es;

-- one row per order item, flagged late or not
SELECT o.order_id,
       i.seller_id,
       c.customer_state,
       YEAR(o.order_delivered_customer_date)  AS yr,
       MONTH(o.order_delivered_customer_date) AS mth,
       i.price,
       i.freight_value,
       CASE WHEN DATEDIFF(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) > 0
            THEN 1 ELSE 0 END AS is_late
INTO #li
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN customers c   ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date >= @start
  AND o.order_delivered_customer_date <  @end;

-- A) overall: revenue from late orders, whole window and Jan-Aug only, by year
WITH scoped AS (
    SELECT 'Jan 2017 - Aug 2018' AS scope, l.* FROM #li l
    UNION ALL
    SELECT 'Jan-Aug only', l.* FROM #li l WHERE mth BETWEEN 1 AND 8
)
SELECT scope,
       COALESCE(CAST(yr AS VARCHAR(10)), 'all years') AS yr,
       COUNT(DISTINCT order_id) AS orders,
       COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END) AS late_orders,
       SUM(price) AS revenue,
       SUM(CASE WHEN is_late = 1 THEN price ELSE 0 END) AS late_revenue,
       1.0 * SUM(CASE WHEN is_late = 1 THEN price ELSE 0 END) / SUM(price) AS late_revenue_share,
       1.0 * COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END) / COUNT(DISTINCT order_id) AS late_order_share,
       SUM(CASE WHEN is_late = 1 THEN price ELSE 0 END)
         / NULLIF(COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END), 0) AS revenue_per_late_order,
       SUM(CASE WHEN is_late = 0 THEN price ELSE 0 END)
         / NULLIF(COUNT(DISTINCT CASE WHEN is_late = 0 THEN order_id END), 0) AS revenue_per_ontime_order,
       SUM(CASE WHEN is_late = 1 THEN freight_value ELSE 0 END) AS late_freight
FROM scoped
GROUP BY scope, ROLLUP (yr)
ORDER BY scope, yr;

-- entity table (state and seller), item-level revenue so nothing is double counted
SELECT 'state' AS entity_type, customer_state AS entity, order_id, is_late, price INTO #ent FROM #li
UNION ALL
SELECT 'seller', seller_id, order_id, is_late, price FROM #li;

WITH s AS (
    SELECT entity_type, entity,
           COUNT(DISTINCT order_id) AS orders,
           COUNT(DISTINCT CASE WHEN is_late = 1 THEN order_id END) AS late_orders,
           SUM(price) AS revenue,
           SUM(CASE WHEN is_late = 1 THEN price ELSE 0 END) AS late_revenue
    FROM #ent
    GROUP BY entity_type, entity
),
t AS (
    SELECT *,
           SUM(orders)       OVER (PARTITION BY entity_type) AS all_orders,
           SUM(late_orders)  OVER (PARTITION BY entity_type) AS all_late_orders,
           SUM(revenue)      OVER (PARTITION BY entity_type) AS all_revenue,
           SUM(late_revenue) OVER (PARTITION BY entity_type) AS all_late_revenue
    FROM s
),
r AS (
    SELECT *,
           1.0 * late_orders / orders           AS late_rate,
           1.0 * all_late_orders / all_orders   AS overall_rate,
           CAST(orders AS FLOAT)                AS n,
           1.0 * all_late_revenue / NULLIF(all_revenue, 0) AS overall_late_rev_share
    FROM t
)
SELECT entity_type, entity, orders, late_orders, revenue, late_revenue,
       late_rate, overall_rate,
       1.0 * late_revenue / NULLIF(revenue, 0)          AS late_rev_share_of_entity,
       1.0 * late_revenue / NULLIF(all_late_revenue, 0) AS share_of_all_late_revenue,
       1.0 * revenue / NULLIF(all_revenue, 0)           AS share_of_all_revenue,
       late_revenue - overall_late_rev_share * revenue  AS excess_late_revenue,
       CASE WHEN orders >= @min_orders AND w.wilson_lower > overall_rate
            THEN 'later than average' ELSE 'not flagged' END AS flag
INTO #es
FROM r
CROSS APPLY (SELECT ((late_rate + @z*@z/(2*n))
                     - @z*SQRT(late_rate*(1-late_rate)/n + @z*@z/(4*n*n))) / (1 + @z*@z/n) AS wilson_lower) w;

-- B) states: late revenue, ranked
SELECT entity AS state, orders, late_orders, revenue, late_revenue, late_rate,
       late_rev_share_of_entity, share_of_all_late_revenue, share_of_all_revenue,
       excess_late_revenue, flag
FROM #es
WHERE entity_type = 'state'
ORDER BY late_revenue DESC;

-- C) top 25 sellers by late revenue, with cumulative share of all late revenue
SELECT TOP 25
       entity AS seller_id, orders, late_orders, revenue, late_revenue, late_rate,
       late_rev_share_of_entity, share_of_all_late_revenue, share_of_all_revenue,
       SUM(share_of_all_late_revenue) OVER (ORDER BY late_revenue DESC ROWS UNBOUNDED PRECEDING) AS cum_share_of_late_revenue,
       excess_late_revenue, flag
FROM #es
WHERE entity_type = 'seller'
ORDER BY late_revenue DESC;

-- D) the flagged "worst" entities as a group
SELECT entity_type,
       COUNT(*) AS entities_flagged,
       SUM(orders) AS orders,
       SUM(revenue) AS revenue,
       SUM(late_revenue) AS late_revenue,
       SUM(share_of_all_late_revenue) AS share_of_all_late_revenue,
       SUM(share_of_all_revenue) AS share_of_all_revenue,
       SUM(excess_late_revenue) AS excess_late_revenue
FROM #es
WHERE flag = 'later than average'
GROUP BY entity_type;