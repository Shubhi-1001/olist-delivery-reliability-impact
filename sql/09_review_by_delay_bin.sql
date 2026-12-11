DECLARE @start DATE = '2017-01-01';
DECLARE @end   DATE = '2018-09-01';   -- exclusive

IF OBJECT_ID('tempdb..#m') IS NOT NULL DROP TABLE #m;

-- one review per order (the latest), then label each order with its delay bin
WITH rv AS (
    SELECT order_id, review_score,
           ROW_NUMBER() OVER (PARTITION BY order_id
                              ORDER BY review_answer_timestamp DESC, review_creation_date DESC) AS rn
    FROM order_reviews
)
SELECT x.bin_no, x.delay_bin, rv.review_score
INTO #m
FROM orders o
JOIN rv ON rv.order_id = o.order_id AND rv.rn = 1
CROSS APPLY (
    SELECT DATEDIFF(day, o.order_estimated_delivery_date, o.order_delivered_customer_date) AS dd
) d
CROSS APPLY (
    SELECT CASE WHEN d.dd <= -8             THEN 1 WHEN d.dd BETWEEN -7 AND -1 THEN 2
                WHEN d.dd = 0               THEN 3 WHEN d.dd BETWEEN 1 AND 3   THEN 4
                WHEN d.dd BETWEEN 4 AND 7   THEN 5 WHEN d.dd BETWEEN 8 AND 14  THEN 6
                WHEN d.dd BETWEEN 15 AND 30 THEN 7 ELSE 8 END AS bin_no,
           CASE WHEN d.dd <= -8             THEN 'a) Early 8+ days'
                WHEN d.dd BETWEEN -7 AND -1 THEN 'b) Early 1-7 days'
                WHEN d.dd = 0               THEN 'c) On the estimated date'
                WHEN d.dd BETWEEN 1 AND 3   THEN 'd) Late 1-3 days'
                WHEN d.dd BETWEEN 4 AND 7   THEN 'e) Late 4-7 days'
                WHEN d.dd BETWEEN 8 AND 14  THEN 'f) Late 8-14 days'
                WHEN d.dd BETWEEN 15 AND 30 THEN 'g) Late 15-30 days'
                ELSE                             'h) Late over 30 days' END AS delay_bin
) x
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND o.order_delivered_customer_date >= @start
  AND o.order_delivered_customer_date <  @end;

-- A) counts matrix, plus summary columns
SELECT COALESCE(delay_bin, 'All orders') AS delay_bin,
       SUM(CASE WHEN review_score = 1 THEN 1 ELSE 0 END) AS score_1,
       SUM(CASE WHEN review_score = 2 THEN 1 ELSE 0 END) AS score_2,
       SUM(CASE WHEN review_score = 3 THEN 1 ELSE 0 END) AS score_3,
       SUM(CASE WHEN review_score = 4 THEN 1 ELSE 0 END) AS score_4,
       SUM(CASE WHEN review_score = 5 THEN 1 ELSE 0 END) AS score_5,
       COUNT(*) AS total_reviews,
       AVG(1.0 * review_score) AS avg_score,
       AVG(CASE WHEN review_score <= 2 THEN 1.0 ELSE 0 END) AS share_1_2_stars,
       AVG(CASE WHEN review_score = 5  THEN 1.0 ELSE 0 END) AS share_5_stars
FROM #m
GROUP BY ROLLUP ((bin_no, delay_bin))
ORDER BY COALESCE(MIN(bin_no), 99);

-- B) row percentages: share of each star rating within each delay bin
SELECT COALESCE(delay_bin, 'All orders') AS delay_bin,
       COUNT(*) AS total_reviews,
       100.0 * SUM(CASE WHEN review_score = 1 THEN 1 ELSE 0 END) / COUNT(*) AS pct_1,
       100.0 * SUM(CASE WHEN review_score = 2 THEN 1 ELSE 0 END) / COUNT(*) AS pct_2,
       100.0 * SUM(CASE WHEN review_score = 3 THEN 1 ELSE 0 END) / COUNT(*) AS pct_3,
       100.0 * SUM(CASE WHEN review_score = 4 THEN 1 ELSE 0 END) / COUNT(*) AS pct_4,
       100.0 * SUM(CASE WHEN review_score = 5 THEN 1 ELSE 0 END) / COUNT(*) AS pct_5
FROM #m
GROUP BY ROLLUP ((bin_no, delay_bin))
ORDER BY COALESCE(MIN(bin_no), 99);

-- C) coverage: how many delivered orders in the window have a review
-- c) coverage: how many delivered orders in the window have a review
SELECT
    COUNT(*) AS delivered_orders,
    SUM(CASE WHEN rev.has_review = 1 THEN 1 ELSE 0 END) AS with_review
FROM orders o
OUTER APPLY (
    SELECT TOP (1) 1 AS has_review
    FROM order_reviews r
    WHERE r.order_id = o.order_id
) rev
WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date >= @start
    AND o.order_delivered_customer_date < @end;

