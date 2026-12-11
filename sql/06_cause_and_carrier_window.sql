----handover analysis
SELECT 
	T.seller_id,
	LATE_SCORE,
	AVG_DELAY_IN_SHIPPING
FROM(
	SELECT 
		oi.seller_id,
		AVG(DATEDIFF(day,CAST(order_delivered_carrier_date AS DATE),CAST(shipping_limit_date AS DATE))) AS AVG_DELAY_IN_SHIPPING,
		SUM(DATEDIFF(day,CAST(order_delivered_carrier_date AS DATE),CAST(shipping_limit_date AS DATE))) AS TOTAL_NO_OF_DELAYS
	FROM orders AS O
	LEFT JOIN order_items AS oi
	ON O.order_id = OI.order_id
	WHERE 
		O.order_status = 'delivered' AND 
		CAST(shipping_limit_date AS DATE) > CAST(order_delivered_carrier_date AS DATE)
	GROUP BY oi.seller_id) T
LEFT JOIN seller_score_card ON T.seller_id=seller_score_card.seller_id



--logistic analysis
--CREATE VIEW lead_time_gap AS
SELECT 
	O.order_id,
	O.order_purchase_timestamp,
	O.order_approved_at,
	O.order_delivered_customer_date,
	O.order_estimated_delivery_date,
	datediff(day,O.order_purchase_timestamp,O.order_delivered_customer_date) AS lead_time,
	datediff(day,O.order_purchase_timestamp,O.order_estimated_delivery_date) AS promised_lead_time,
	datediff(day,datediff(day,O.order_purchase_timestamp,O.order_estimated_delivery_date), datediff(day,O.order_purchase_timestamp,O.order_delivered_customer_date)) AS promise_gap,
	datediff(day,O.order_estimated_delivery_date,O.order_delivered_customer_date) AS delay_in_delivery,
	DATENAME(Month,O.order_delivered_customer_date) AS month_,
	YEAR(O.order_delivered_customer_date) AS year_
FROM orders AS O
WHERE 
	order_status = 'delivered' 


--handover analysis
--CREATE VIEW ratio_of_shipping_delay_to_delivery_delay AS
SELECT 
	oi.order_id,
	DATEDIFF(day,CAST(order_delivered_carrier_date AS DATE),CAST(shipping_limit_date AS DATE)) AS DELAY_IN_SHIPPING,
	datediff(day,O.order_delivered_customer_date,O.order_estimated_delivery_date) AS delay_in_delivery,
	ROUND(DATEDIFF(day,CAST(order_delivered_carrier_date AS DATE),CAST(shipping_limit_date AS DATE))*1.0/datediff(day,O.order_delivered_customer_date,O.order_estimated_delivery_date),3) AS RATIO
FROM orders AS O
LEFT JOIN order_items AS oi
ON O.order_id = OI.order_id
WHERE 
	O.order_status = 'delivered' 
	AND CAST(shipping_limit_date AS DATE) > CAST(order_delivered_carrier_date AS DATE) 
	AND datediff(day,O.order_delivered_customer_date,O.order_estimated_delivery_date) > 0