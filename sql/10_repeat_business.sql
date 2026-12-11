/* late impacts repeat customers*/
DECLARE @follow_days INT  = 180;      -- how long after the first delivery we look for a repeat order
DECLARE @first_from  DATE = '2017-01-01';
DECLARE @data_end    DATE = '2018-08-21';
DECLARE @z           FLOAT = 1.96;

SELECT @data_end AS data_end_used;    -- check: if this is later than about 2018-08-29, set it by hand

IF OBJECT_ID('tempdb..#f') IS NOT NULL DROP TABLE #f;

WITH ord AS (
    SELECT c.customer_unique_id,
           o.order_id, o.order_status,
           o.order_purchase_timestamp      AS purchased,
           o.order_delivered_customer_date AS delivered,
           o.order_estimated_delivery_date AS estimated,
           ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                              ORDER BY o.order_purchase_timestamp, o.order_id) AS rn
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
),
rv AS (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (PARTITION BY order_id
                              ORDER BY review_answer_timestamp DESC, review_creation_date DESC) AS rn
    FROM order_reviews
),
first_o AS (   -- each customer's first order, kept only if delivered and with a full follow-up window
    SELECT *, DATEDIFF(day, estimated, delivered) AS dd
    FROM ord
    WHERE rn = 1
      AND order_status = 'delivered'
      AND delivered IS NOT NULL AND estimated IS NOT NULL
      AND delivered >= @first_from
      AND DATEADD(day, @follow_days, delivered) <= @data_end
)
SELECT f.customer_unique_id,
       f.order_id,
       f.dd,
       CASE WHEN f.dd <= 0              THEN 1 WHEN f.dd BETWEEN 1 AND 7  THEN 2
            WHEN f.dd BETWEEN 8 AND 14  THEN 3 ELSE 4 END AS bin_no,
       CASE WHEN f.dd <= 0              THEN 'a) On time or early'
            WHEN f.dd BETWEEN 1 AND 7   THEN 'b) Late 1-7 days'
            WHEN f.dd BETWEEN 8 AND 14  THEN 'c) Late 8-14 days'
            ELSE                             'd) Late 15+ days' END AS delay_bin,
       CASE WHEN EXISTS (SELECT 1 FROM ord x
                         WHERE x.customer_unique_id = f.customer_unique_id
                           AND x.rn > 1
                           AND x.order_status NOT IN ('canceled', 'unavailable')
                           AND x.purchased >= f.delivered
                           AND x.purchased <  DATEADD(day, @follow_days, f.delivered))
            THEN 1 ELSE 0 END AS repeated,
       rv.review_score
INTO #f
FROM first_o f
LEFT JOIN rv ON rv.order_id = f.order_id AND rv.rn = 1;

-- A) repeat rate by delay bin of the first order, with 95% Wilson interval
WITH g AS (
    SELECT bin_no, delay_bin, COUNT(*) AS customers, SUM(repeated) AS repeaters
    FROM #f
    GROUP BY bin_no, delay_bin
)
SELECT delay_bin, customers, repeaters,
       r.p AS repeat_rate,
       ((r.p + @z*@z/(2*r.n)) - @z*SQRT(r.p*(1-r.p)/r.n + @z*@z/(4*r.n*r.n))) / (1 + @z*@z/r.n) AS rate_lower,
       ((r.p + @z*@z/(2*r.n)) + @z*SQRT(r.p*(1-r.p)/r.n + @z*@z/(4*r.n*r.n))) / (1 + @z*@z/r.n) AS rate_upper
FROM g
CROSS APPLY (SELECT CAST(customers AS FLOAT) AS n, 1.0 * repeaters / customers AS p) r
ORDER BY bin_no;

-- B) on time or early vs late, with the difference in repeat rate and its 95% interval
WITH g AS (
    SELECT CASE WHEN dd > 0 THEN 'Late' ELSE 'On time or early' END AS grp,
           COUNT(*) AS n, SUM(repeated) AS k
    FROM #f
    GROUP BY CASE WHEN dd > 0 THEN 'Late' ELSE 'On time or early' END
),
p AS (SELECT grp, n, k, CAST(1.0 * k / n AS FLOAT) AS rate FROM g)
SELECT o.n AS ontime_customers, o.k AS ontime_repeaters, o.rate AS ontime_repeat_rate,
       l.n AS late_customers,   l.k AS late_repeaters,   l.rate AS late_repeat_rate,
       l.rate - o.rate AS diff_late_minus_ontime,
       (l.rate - o.rate) - @z*SQRT(l.rate*(1-l.rate)/l.n + o.rate*(1-o.rate)/o.n) AS diff_lower,
       (l.rate - o.rate) + @z*SQRT(l.rate*(1-l.rate)/l.n + o.rate*(1-o.rate)/o.n) AS diff_upper,
       l.rate / NULLIF(o.rate, 0) AS rate_ratio
FROM p l
JOIN p o ON l.grp = 'Late' AND o.grp = 'On time or early';

-- C) the mechanism: repeat rate by the review score of the first order
SELECT review_score, COUNT(*) AS customers, SUM(repeated) AS repeaters,
       1.0 * SUM(repeated) / COUNT(*) AS repeat_rate
FROM #f
GROUP BY review_score
ORDER BY review_score;

-- D) coverage and baseline
SELECT COUNT(*) AS eligible_customers,
       SUM(repeated) AS repeaters,
       1.0 * SUM(repeated) / COUNT(*) AS overall_repeat_rate,
       MIN(CAST(dd AS INT)) AS min_delay, MAX(dd) AS max_delay
FROM #f;