--concentartion by city: no conclusive pattern	
SELECT 
	AVG(t.delay) AS avg,
	COUNT(t.delay) AS n,
	C.customer_city
FROM
	(SELECT 
			order_id,
			customer_id,
			DATEDIFF(day,order_estimated_delivery_date,order_delivered_customer_date) delay
		
	FROM orders
	WHERE order_status = 'delivered' AND CAST(order_estimated_delivery_date AS DATE) < CAST(order_delivered_customer_date AS DATE)) t --DELAYS COUNT ONLY IF THEY ARE GREATER THAN A DAY
JOIN customers AS C
ON t.customer_id = C.customer_id
GROUP BY customer_city
ORDER BY AVG(t.delay) DESC;


----concentartion by seller
/*methodology of score: late_score = proportion of delayed orders * average number of days delayed*/ 


--PROPORTION OF LATE DELIVERIES (METRIC B)
--CREATE VIEW state_score_card AS
SELECT
	--COUNT(t.order_id) AS no_if_delivered_orders,
	--COUNT(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN t.order_id END) AS no_of_delays,
	--AVG(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) END)AS AVG_delay_days,
	--COUNT(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN t.order_id END)*1.0 / COUNT(t.order_id) AS ratio_of_delayed_orders,
	C.customer_state,
	ROUND(AVG(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) END) * COUNT(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN t.order_id END)*1.0/COUNT(t.order_id), 3) AS LATE_SCORE
FROM
	(SELECT * FROM orders WHERE order_status = 'delivered') t
LEFT JOIN customers AS C
ON t.customer_id = C.customer_id
GROUP BY C.customer_state;
