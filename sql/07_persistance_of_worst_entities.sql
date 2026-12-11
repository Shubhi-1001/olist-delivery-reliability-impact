DECLARE @start      DATE  = '2017-01-01';
DECLARE @split      DATE  = '2018-01-01';   -- period 1 = before this date, period 2 = from this date
DECLARE @end        DATE  = '2018-09-01';   -- exclusive
DECLARE @min_orders INT   = 30;             -- per entity, required in EACH period
DECLARE @z          FLOAT = 1.96;           -- 95% flag rule (use 3.09 for the stricter 99.8% rule)
DECLARE @topk       INT   = 10;             -- size of the "worst list" for the overlap check

IF OBJECT_ID('tempdb..#pe') IS NOT NULL DROP TABLE #pe;
IF OBJECT_ID('tempdb..#ps') IS NOT NULL DROP TABLE #ps;
IF OBJECT_ID('tempdb..#pw') IS NOT NULL DROP TABLE #pw;

-- one row per delivered order and entity, tagged with its period
WITH o AS (
    SELECT ord.order_id,
           c.customer_state,
           CASE WHEN ord.order_delivered_customer_date < @split THEN 1 ELSE 2 END AS period,
           CASE WHEN DATEDIFF(day, ord.order_estimated_delivery_date, ord.order_delivered_customer_date) > 0
                THEN 1 ELSE 0 END AS is_late
    FROM orders ord
    JOIN customers c ON c.customer_id = ord.customer_id
    WHERE ord.order_status = 'delivered'
      AND ord.order_delivered_customer_date IS NOT NULL
      AND ord.order_estimated_delivery_date IS NOT NULL
      AND ord.order_delivered_customer_date >= @start
      AND ord.order_delivered_customer_date <  @end
)
SELECT 'state' AS entity_type, customer_state AS entity, period, order_id, is_late
INTO #pe
FROM o
UNION ALL
SELECT 'seller', s.seller_id, o.period, o.order_id, o.is_late
FROM o
JOIN (SELECT DISTINCT order_id, seller_id FROM order_items) s ON s.order_id = o.order_id
UNION ALL
SELECT 'category', k.category, o.period, o.order_id, o.is_late
FROM o
JOIN (SELECT DISTINCT i.order_id,
             COALESCE(t.column2, p.product_category_name, 'unknown') AS category
      FROM order_items i
      JOIN products p ON p.product_id = i.product_id
      LEFT JOIN product_category_name_translation t
             ON t.column1 = p.product_category_name) k
  ON k.order_id = o.order_id;

-- per entity and period: volume, late rate, and the flag
WITH s AS (
    SELECT entity_type, entity, period,
           COUNT(*) AS orders, SUM(is_late) AS late_orders
    FROM #pe
    GROUP BY entity_type, entity, period
),
t AS (
    SELECT *,
           1.0 * SUM(late_orders) OVER (PARTITION BY entity_type, period)
               / SUM(orders)      OVER (PARTITION BY entity_type, period) AS overall_rate
    FROM s
),
r AS (
    SELECT *, 1.0 * late_orders / orders AS late_rate, CAST(orders AS FLOAT) AS n
    FROM t
)
SELECT entity_type, entity, period, orders, late_orders, late_rate, overall_rate,
       CASE WHEN orders >= @min_orders AND w.wl > overall_rate THEN 1 ELSE 0 END AS flagged
INTO #ps
FROM r
CROSS APPLY (SELECT ((late_rate + @z*@z/(2*n))
                     - @z*SQRT(late_rate*(1-late_rate)/n + @z*@z/(4*n*n))) / (1 + @z*@z/n) AS wl) w;

-- one row per entity that is established (enough orders) in BOTH periods
SELECT a.entity_type, a.entity,
       a.orders AS orders_p1,      b.orders AS orders_p2,
       a.late_orders AS late_p1,   b.late_orders AS late_p2,
       a.late_rate AS rate_p1,     b.late_rate AS rate_p2,
       a.overall_rate AS overall_p1, b.overall_rate AS overall_p2,
       a.flagged AS flag_p1,       b.flagged AS flag_p2
INTO #pw
FROM #ps a
JOIN #ps b ON b.entity_type = a.entity_type AND b.entity = a.entity AND a.period = 1 AND b.period = 2
WHERE a.orders >= @min_orders AND b.orders >= @min_orders;

-- A) coverage: how many entities the persistence question can be asked about
SELECT p.entity_type,
       COUNT(DISTINCT CASE WHEN p.period = 1 AND p.orders >= @min_orders THEN p.entity END) AS eligible_p1,
       COUNT(DISTINCT CASE WHEN p.period = 2 AND p.orders >= @min_orders THEN p.entity END) AS eligible_p2,
       (SELECT COUNT(*) FROM #pw w WHERE w.entity_type = p.entity_type) AS eligible_both,
       SUM(CASE WHEN p.period = 1 AND p.flagged = 1 THEN 1 ELSE 0 END) AS flagged_p1,
       SUM(CASE WHEN p.period = 2 AND p.flagged = 1 THEN 1 ELSE 0 END) AS flagged_p2
FROM #ps p
GROUP BY p.entity_type;

-- B) flag transition: do P1-flagged entities stay flagged in P2?
WITH m AS (
    SELECT entity_type,
           SUM(CASE WHEN flag_p1 = 1 AND flag_p2 = 1 THEN 1 ELSE 0 END) AS flagged_both,
           SUM(CASE WHEN flag_p1 = 1 AND flag_p2 = 0 THEN 1 ELSE 0 END) AS flagged_p1_only,
           SUM(CASE WHEN flag_p1 = 0 AND flag_p2 = 1 THEN 1 ELSE 0 END) AS flagged_p2_only,
           SUM(CASE WHEN flag_p1 = 0 AND flag_p2 = 0 THEN 1 ELSE 0 END) AS flagged_neither
    FROM #pw
    GROUP BY entity_type
)
SELECT entity_type, flagged_both, flagged_p1_only, flagged_p2_only, flagged_neither,
       1.0 * flagged_both / NULLIF(flagged_both + flagged_p1_only, 0)      AS pct_of_p1_flagged_still_flagged,
       1.0 * flagged_p2_only / NULLIF(flagged_p2_only + flagged_neither, 0) AS pct_of_p1_unflagged_flagged_in_p2,
       1.0 * flagged_both * flagged_neither / NULLIF(1.0 * flagged_p1_only * flagged_p2_only, 0) AS odds_ratio
FROM m;

-- C) rank correlation (Spearman) of late rates across the two periods
WITH rk AS (
    SELECT entity_type,
           CAST((RANK() OVER (PARTITION BY entity_type ORDER BY rate_p1)
                 + COUNT(*) OVER (PARTITION BY entity_type)
                 - RANK() OVER (PARTITION BY entity_type ORDER BY rate_p1 DESC) + 1) / 2.0 AS FLOAT) AS x,
           CAST((RANK() OVER (PARTITION BY entity_type ORDER BY rate_p2)
                 + COUNT(*) OVER (PARTITION BY entity_type)
                 - RANK() OVER (PARTITION BY entity_type ORDER BY rate_p2 DESC) + 1) / 2.0 AS FLOAT) AS y
    FROM #pw
),
a AS (
    SELECT entity_type, CAST(COUNT(*) AS FLOAT) AS n,
           SUM(x) AS sx, SUM(y) AS sy, SUM(x*y) AS sxy, SUM(x*x) AS sxx, SUM(y*y) AS syy
    FROM rk
    GROUP BY entity_type
)
SELECT entity_type, n AS entities,
       (n*sxy - sx*sy) / NULLIF(SQRT((n*sxx - sx*sx) * (n*syy - sy*sy)), 0) AS spearman_rho
FROM a;

-- D) overlap of the top-K worst lists, against what chance would give
WITH r AS (
    SELECT entity_type, entity,
           ROW_NUMBER() OVER (PARTITION BY entity_type ORDER BY rate_p1 DESC, orders_p1 DESC) AS rk1,
           ROW_NUMBER() OVER (PARTITION BY entity_type ORDER BY rate_p2 DESC, orders_p2 DESC) AS rk2,
           COUNT(*) OVER (PARTITION BY entity_type) AS n
    FROM #pw
)
SELECT entity_type, MAX(n) AS entities, @topk AS k,
       SUM(CASE WHEN rk1 <= @topk AND rk2 <= @topk THEN 1 ELSE 0 END) AS overlap,
       1.0 * @topk * @topk / MAX(n) AS expected_overlap_by_chance
FROM r
GROUP BY entity_type;

-- E) do P1-flagged entities still run later than the rest in P2?
SELECT entity_type, flag_p1,
       COUNT(*) AS entities,
       SUM(orders_p2) AS orders_p2,
       SUM(late_p2)   AS late_p2,
       1.0 * SUM(late_p2) / SUM(orders_p2) AS late_rate_p2,
       1.0 * SUM(SUM(late_p2))   OVER (PARTITION BY entity_type)
           / SUM(SUM(orders_p2)) OVER (PARTITION BY entity_type) AS all_eligible_late_rate_p2,
       (1.0 * SUM(late_p2) / SUM(orders_p2))
         / (1.0 * SUM(SUM(late_p2)) OVER (PARTITION BY entity_type)
                / SUM(SUM(orders_p2)) OVER (PARTITION BY entity_type)) AS lift_vs_eligible
FROM #pw
GROUP BY entity_type, flag_p1
ORDER BY entity_type, flag_p1 DESC;

-- F) the named entities: persistent, faded, and newly bad
SELECT entity_type, entity,
       CASE WHEN flag_p1 = 1 AND flag_p2 = 1 THEN 'persistent'
            WHEN flag_p1 = 1                 THEN 'flagged in P1 only'
            ELSE                                  'flagged in P2 only' END AS status,
       orders_p1, orders_p2,
       rate_p1, overall_p1, rate_p1 / overall_p1 AS lift_p1,
       rate_p2, overall_p2, rate_p2 / overall_p2 AS lift_p2
FROM #pw
WHERE flag_p1 = 1 OR flag_p2 = 1
ORDER BY entity_type, status, orders_p2 DESC;