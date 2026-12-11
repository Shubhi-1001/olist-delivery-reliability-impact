--CREATE VIEW concentration_by_seller AS
SELECT
	seller_id,
	no_of_delays,
	no_of_deliveries,
	SUM(T.no_of_deliveries) OVER(ORDER BY T.no_of_deliveries DESC)*1.0 / SUM(T.no_of_deliveries) OVER()  AS volume_share,
	SUM(T.no_of_delays) OVER(ORDER BY T.no_of_deliveries DESC)*1.0 / SUM(T.no_of_delays) OVER() AS delay_share,
	ROUND(PERCENT_RANK() OVER(ORDER BY no_of_delays DESC),3) AS prcentile_by_seller3
FROM
	(SELECT 
			COUNT(t.order_id) AS no_of_deliveries,
			COUNT(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN t.order_id END) AS no_of_delays,
			AVG(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) END) AS AVG_delay_days,
			COUNT(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN t.order_id END)*1.0/COUNT(t.order_id) AS ratio_of_delayed_orders,
			oi.seller_id
			--ROUND(AVG(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) END) * COUNT(CASE WHEN DATEDIFF(day,CAST(t.order_ESTIMATED_delivery_date AS DATE),CAST(t.order_delivered_customer_date AS DATE)) > 0 THEN t.order_id END)*1.0/COUNT(t.order_id), 3) AS LATE_SCORE
		FROM
			(SELECT * FROM orders WHERE order_status = 'delivered') t
		LEFT JOIN order_items AS oi ON oi.order_id = t.order_id
		WHERE order_item_id = 1 
		GROUP BY seller_id) T