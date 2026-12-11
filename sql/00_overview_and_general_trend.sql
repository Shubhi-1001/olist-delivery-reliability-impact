--how bad is the delivery problem?

--CREATE VIEW delay_table AS
	SELECT 
		order_id,
		CAST(order_delivered_customer_date AS DATE) AS actual_delivery,
		CAST(order_estimated_delivery_date AS DATE) AS estimated_delivery,
		DATEDIFF(day,order_estimated_delivery_date,order_delivered_customer_date) AS delay_IN_DAYS
	FROM orders
	WHERE order_status = 'delivered' 
		AND CAST(order_estimated_delivery_date AS DATE) < CAST(order_delivered_customer_date AS DATE)



--Is it getting bad overtime?

/* year to year change*/
SELECT 
	YEAR(order_delivered_customer_date) AS year_of_delivery,
	COUNT(YEAR(order_delivered_customer_date)) AS n
	--COUNT(CASE WHEN CAST(order_estimated_delivery_date AS DATE) < CAST(order_delivered_customer_date AS DATE) THEN YEAR(order_delivered_customer_date) ELSE 0) AS late_n
FROM orders
GROUP BY YEAR(order_delivered_customer_date)
HAVING YEAR(order_delivered_customer_date) = 2017 OR YEAR(order_delivered_customer_date) = 2018;



