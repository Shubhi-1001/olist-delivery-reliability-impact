DECLARE @threshold INT = 50;   -- days late that counts as an outlier

-- build once: all delivered orders with the dates needed
IF OBJECT_ID('tempdb..#d') IS NOT NULL DROP TABLE #d;

SELECT order_id,
       order_purchase_timestamp      AS purchased,
       order_approved_at             AS approved,
       order_delivered_carrier_date  AS handed_over,
       order_delivered_customer_date AS delivered,
       order_estimated_delivery_date AS estimated,
       DATEDIFF(day, order_estimated_delivery_date, order_delivered_customer_date) AS delay_days
INTO #d
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

-- 1) Date-sequence errors: outliers vs everything else
SELECT CASE WHEN delay_days >= @threshold THEN 'outlier' ELSE 'other orders' END AS grp,
       COUNT(*) AS orders,
       SUM(CASE WHEN delivered   < purchased THEN 1 ELSE 0 END) AS delivered_before_purchase,
       SUM(CASE WHEN estimated   < purchased THEN 1 ELSE 0 END) AS estimate_before_purchase,
       SUM(CASE WHEN approved    < purchased THEN 1 ELSE 0 END) AS approved_before_purchase,
       SUM(CASE WHEN handed_over < purchased THEN 1 ELSE 0 END) AS handover_before_purchase,
       SUM(CASE WHEN handed_over > delivered THEN 1 ELSE 0 END) AS handover_after_delivery,
       SUM(CASE WHEN approved    IS NULL     THEN 1 ELSE 0 END) AS missing_approval,
       SUM(CASE WHEN handed_over IS NULL     THEN 1 ELSE 0 END) AS missing_handover
FROM #d
GROUP BY CASE WHEN delay_days >= @threshold THEN 'outlier' ELSE 'other orders' END;

-- 2) The worst outliers, with every date and stage duration
SELECT TOP 50
       order_id, purchased, approved, handed_over, delivered, estimated,
       delay_days,
       DATEDIFF(day, purchased,   estimated)  AS promised_lead_days,
       DATEDIFF(day, purchased,   delivered)  AS actual_lead_days,
       DATEDIFF(day, purchased,   handed_over) AS days_to_handover,
       DATEDIFF(day, handed_over, delivered)  AS days_in_transit
FROM #d
WHERE delay_days >= @threshold
ORDER BY delay_days DESC;

-- 3) Where does the delay sit in the outliers?
SELECT CASE
         WHEN handed_over IS NULL THEN 'no handover date'
         WHEN handed_over > delivered THEN 'handover after delivery (date error)'
         WHEN DATEDIFF(day, purchased, handed_over) > 30
          AND DATEDIFF(day, handed_over, delivered) > 30 THEN 'slow handover and slow transit'
         WHEN DATEDIFF(day, purchased, handed_over) > 30 THEN 'slow handover (over 30 days)'
         WHEN DATEDIFF(day, handed_over, delivered) > 30 THEN 'slow transit (over 30 days)'
         ELSE 'neither stage over 30 days'
       END AS where_delay_sits,
       COUNT(*) AS orders
FROM #d
WHERE delay_days >= @threshold
GROUP BY CASE
         WHEN handed_over IS NULL THEN 'no handover date'
         WHEN handed_over > delivered THEN 'handover after delivery (date error)'
         WHEN DATEDIFF(day, purchased, handed_over) > 30
          AND DATEDIFF(day, handed_over, delivered) > 30 THEN 'slow handover and slow transit'
         WHEN DATEDIFF(day, purchased, handed_over) > 30 THEN 'slow handover (over 30 days)'
         WHEN DATEDIFF(day, handed_over, delivered) > 30 THEN 'slow transit (over 30 days)'
         ELSE 'neither stage over 30 days'
       END
ORDER BY orders DESC;