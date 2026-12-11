DECLARE @follow_days INT      = 180;
DECLARE @first_from  DATE     = '2017-01-01';
DECLARE @window_end  DATE     = '2018-09-01';      -- exclusive
DECLARE @data_end    DATETIME = '2018-08-29';      -- use the value you set in the repeat-business query

IF OBJECT_ID('tempdb..#ord')   IS NOT NULL DROP TABLE #ord;
IF OBJECT_ID('tempdb..#first') IS NOT NULL DROP TABLE #first;

-- every order, with customer, timing and item revenue
SELECT c.customer_unique_id, o.order_id, o.order_status,
       o.order_purchase_timestamp      AS purchased,
       o.order_delivered_customer_date AS delivered,
       o.order_estimated_delivery_date AS estimated,
       ISNULL(i.revenue, 0)            AS revenue,
       ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                          ORDER BY o.order_purchase_timestamp, o.order_id) AS rn
INTO #ord
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN (SELECT order_id, SUM(price) AS revenue FROM order_items GROUP BY order_id) i
       ON i.order_id = o.order_id;

-- each customer's first order, delivered inside the window
SELECT *,
       CASE WHEN DATEDIFF(day, estimated, delivered) > 0 THEN 'late' ELSE 'on time or early' END AS grp
INTO #first
FROM #ord
WHERE rn = 1
  AND order_status = 'delivered'
  AND delivered IS NOT NULL AND estimated IS NOT NULL
  AND delivered >= @first_from AND delivered < @window_end;

-- A) late-order customers over the whole window (no follow-up requirement)
SELECT grp, COUNT(*) AS customers,
       SUM(revenue) AS first_order_revenue,
       AVG(revenue) AS avg_first_order_value
FROM #first
GROUP BY grp;

-- B) value of repeat orders, for customers with a full follow-up window
WITH cohort AS (
    SELECT * FROM #first WHERE DATEADD(day, @follow_days, delivered) <= @data_end
),
rep AS (
    SELECT f.customer_unique_id, x.order_id, x.revenue
    FROM cohort f
    JOIN #ord x ON x.customer_unique_id = f.customer_unique_id
               AND x.rn > 1
               AND x.order_status NOT IN ('canceled', 'unavailable')
               AND x.purchased >= f.delivered
               AND x.purchased <  DATEADD(day, @follow_days, f.delivered)
)
SELECT c.grp,
       COUNT(DISTINCT c.customer_unique_id) AS cohort_customers,
       COUNT(DISTINCT r.customer_unique_id) AS repeaters,
       COUNT(r.order_id)                    AS repeat_orders,
       1.0 * COUNT(r.order_id) / NULLIF(COUNT(DISTINCT r.customer_unique_id), 0) AS repeat_orders_per_repeater,
       SUM(r.revenue) / NULLIF(COUNT(r.order_id), 0)                     AS avg_value_per_repeat_order,
       SUM(r.revenue) / NULLIF(COUNT(DISTINCT r.customer_unique_id), 0)  AS followup_revenue_per_repeater,
       SUM(r.revenue) / NULLIF(COUNT(DISTINCT c.customer_unique_id), 0)  AS followup_revenue_per_customer
FROM cohort c
LEFT JOIN rep r ON r.customer_unique_id = c.customer_unique_id
GROUP BY c.grp;