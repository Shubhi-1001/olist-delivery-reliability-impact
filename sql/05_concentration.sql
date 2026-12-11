DECLARE @start DATE = '2017-01-01';
DECLARE @end   DATE = '2018-09-01';   -- exclusive

IF OBJECT_ID('tempdb..#o')   IS NOT NULL DROP TABLE #o;
IF OBJECT_ID('tempdb..#ent') IS NOT NULL DROP TABLE #ent;

-- one row per delivered order
SELECT o.order_id,
       c.customer_state,
       CASE WHEN x.dd > 0 THEN 1    ELSE 0 END AS is_late,
       CASE WHEN x.dd > 0 THEN x.dd ELSE 0 END AS late_days
INTO #o
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
CROSS APPLY (SELECT DATEDIFF(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) AS dd) x
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date >= @start
  AND o.order_delivered_customer_date <  @end;

-- one row per order x entity (state, seller, category)
SELECT 'state' AS entity_type, customer_state AS entity, order_id, is_late, late_days
INTO #ent
FROM #o
UNION ALL
SELECT 'seller', s.seller_id, o.order_id, o.is_late, o.late_days
FROM #o o
JOIN (SELECT DISTINCT order_id, seller_id FROM order_items) s ON s.order_id = o.order_id
UNION ALL
SELECT 'category', k.category, o.order_id, o.is_late, o.late_days
FROM #o o
JOIN (SELECT DISTINCT i.order_id,
             COALESCE(t.column2, p.product_category_name, 'unknown') AS category
      FROM order_items i
      JOIN products p ON p.product_id = i.product_id
      LEFT JOIN product_category_name_translation t
             ON t.column1 = p.product_category_name) k
  ON k.order_id = o.order_id;

DECLARE @entity_type VARCHAR(10) = 'state';   -- 'state', 'seller' or 'category'
DECLARE @min_orders  INT   = 30;              -- ignore entities with fewer orders
DECLARE @z           FLOAT = 1.96;

WITH s AS (
    SELECT entity,
           COUNT(*)       AS orders,
           SUM(is_late)   AS late_orders,
           SUM(late_days) AS total_late_days
    FROM #ent
    WHERE entity_type = @entity_type
    GROUP BY entity
),
t AS (
    SELECT *,
           SUM(orders)         OVER () AS all_orders,
           SUM(late_orders)    OVER () AS all_late,
           SUM(total_late_days) OVER () AS all_late_days
    FROM s
),
r AS (
    SELECT entity, orders, late_orders,
           1.0 * orders / all_orders       AS volume_share,
           1.0 * late_orders / all_late    AS late_share,
           1.0 * late_orders / orders      AS late_rate,
           1.0 * all_late / all_orders     AS overall_rate,
           CAST(orders AS FLOAT)           AS n,
           1.0 * total_late_days / orders  AS avg_days_late_per_order,
           (1.0 * total_late_days / NULLIF(late_orders, 0))
             / (1.0 * all_late_days / all_late) AS severity_ratio
    FROM t
),
w AS (
    SELECT *,
        ((late_rate + @z*@z/(2*n)) - @z*SQRT(late_rate*(1-late_rate)/n + @z*@z/(4*n*n))) / (1 + @z*@z/n) AS rate_lower,
        ((late_rate + @z*@z/(2*n)) + @z*SQRT(late_rate*(1-late_rate)/n + @z*@z/(4*n*n))) / (1 + @z*@z/n) AS rate_upper
    FROM r
)
SELECT ROW_NUMBER() OVER (ORDER BY orders DESC) AS volume_rank,
       entity, orders, late_orders,
       volume_share, late_share,
       late_share / volume_share AS lift,
       late_rate, rate_lower, rate_upper,
       CASE WHEN rate_lower > overall_rate THEN 'later than average'
            WHEN rate_upper < overall_rate THEN 'better than average'
            ELSE 'not distinguishable' END AS vs_average,
       avg_days_late_per_order,
       severity_ratio,
       (late_share / volume_share) * severity_ratio AS late_score_ratio,
       SUM(volume_share) OVER (ORDER BY orders DESC, entity ROWS UNBOUNDED PRECEDING) AS cumulative_volume_share
FROM w
WHERE orders >= @min_orders




