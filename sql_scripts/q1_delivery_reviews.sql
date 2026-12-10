-- Olist SQL Analysis

-- Main Question: How can Olist grow revenue and customer loyalty by fixing what causes low ratings?
-- Q1.Does late delivery lead to low ratings?
--    How many orders arrive later than the estimated date, by how many days, and how does the average review score change for on-time vs late orders?
---------------------------------------------------------------------------------------------------
USE olist; 
---------------------------------------------------------------------------------------------------
-- SECTION 1: DELIVERY PERFORMANCE
---------------------------------------------------------------------------------------------------
-- 1.1 View table: delivery delay , delivery status and delay_days per delivered order

CREATE OR REPLACE VIEW order_delivery AS
SELECT
	order_id,
    customer_id,   -- To join with other tables later
    DATEDIFF(order_delivered_customer_date,order_purchase_timestamp) AS delivery_days,
	DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) AS delivery_delay, 
	CASE
		WHEN DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) < 0 THEN 'early'
		WHEN DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) = 0 THEN 'on-time'
		ELSE 'late'
	END AS delivery_status,
    CASE
		WHEN DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) < 0 THEN 'early'
		WHEN DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) = 0 THEN 'on-time'
		WHEN DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) <= 3 THEN '1-3 days'
		WHEN DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) <= 7 THEN '4-7 days'
		WHEN DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date) <= 14 THEN '8-14 days'
		ELSE '15+ days'
	END AS delay_days
FROM orders
WHERE order_status = 'delivered' AND
order_delivered_customer_date IS NOT NULL;

SELECT * FROM order_delivery LIMIT 10;

------------------------------------------------------------------------------------------------------
-- 1.2 Checking the counts and shares of delivery statuses

SELECT 
	delivery_status,
	count(*) AS delivery_count,
    ROUND(count(*)*100.0/SUM(count(*)) OVER(),1) AS delivery_percentage
FROM order_delivery
GROUP BY delivery_status;

-- INSIGHT: Around 7% of the orders are delivered late

--------------------------------------------------------------------------------------------------------
-- 1.3 How many orders arrive later than the estimated date, by how many days
SELECT delay_days,
    COUNT(*) AS num_orders,
    ROUND(count(*)*100.0/SUM(count(*)) OVER(),1) AS percent_orders
FROM order_delivery
WHERE delivery_status = 'late'
GROUP BY delay_days
ORDER BY percent_orders DESC;

-- About 22% of late deliveries are late by 8-14 days and 21% are late by 15+ days.

--------------------------------------------------------------------------------------------------------
-- SECTION 2: REVIEWS
--------------------------------------------------------------------------------------------------------
-- 2.1 checking the counts and shares of reviews

SELECT 
	review_score,
    count(*) AS reviews_count,
    ROUND(count(*)*100.0/SUM(count(*)) OVER(),1) AS reviews_percentage
FROM reviews
GROUP BY review_score
ORDER BY reviews_percentage DESC;

-- INSIGHT:Around 15% of the orders are of lower reviews(1,2)

--------------------------------------------------------------------------------------------------------

-- 2.2 View: Creating a view for checking the reasons for low reviews with key words related to delivery, product, refund. 
-- Keywords were chosen from common Portuguese complaint words and extended with the most frequent words found in 1–2 star reviews (in Python).

-- Product keywords:  quebrad = broken, defeito = defect, danific = damaged, errad = wrong,diferente = different, falt = missing, qualidade = quality, so veio = only came
-- Delivery keywords: atras = delay, prazo = deadline, demor = took long, recebi = received (nao recebi = didn't receive),nao chegou = didn't arrive, ainda = still, 
--                    ate agora / ate hoje = until now / today, entreg = delivery / delivered, aguard = waiting, rastre = tracking
-- Refund keywords:   devolu = return, reembolso = refund, cancel = cancel, estorno = chargeback
-- General complaint keywords: pessim = terrible, ruim = bad, nao recomend = don't recommend, horrivel = horrible


CREATE OR REPLACE VIEW low_rating_reasons AS
SELECT 
	review_id,
	order_id,
    review_score,
    message_clean,
	 CASE
        WHEN message_clean LIKE '%quebrad%' OR message_clean LIKE '%defeito%' OR message_clean LIKE '%danific%' OR message_clean LIKE '%errad%'
			OR message_clean LIKE '%diferente%' OR message_clean LIKE '%falt%' OR message_clean LIKE '%qualidade%' OR message_clean LIKE '%so veio%' THEN 'product_issue'
        WHEN message_clean LIKE '%atras%' OR message_clean LIKE '%prazo%' OR message_clean LIKE '%demor%' OR message_clean LIKE '%recebi%' OR message_clean LIKE '%nao chegou%' 
			OR message_clean LIKE '%ainda%' OR message_clean LIKE '%ate agora%' OR message_clean LIKE '%ate hoje%' OR message_clean LIKE '%entreg%' OR message_clean LIKE '%aguard%'
			OR message_clean LIKE '%rastre%' THEN 'delivery_issue'
        WHEN message_clean LIKE '%devolu%' OR message_clean LIKE '%reembolso%' OR message_clean LIKE '%cancel%' OR message_clean LIKE '%estorno%' THEN 'refund_issue'
        WHEN message_clean LIKE '%pessim%' OR message_clean LIKE '%ruim%' OR message_clean LIKE '%nao recomend%' OR message_clean LIKE '%horrivel%' THEN 'general_complaint'
        ELSE 'other_issue'
	END AS issue_type
FROM reviews
WHERE review_score <= 2 AND 
message_clean IS NOT NULL;

--------------------------------------------------------------------------------------------------------
-- 2.3 Counts and shares of low-rating reasons

SELECT issue_type,
	count(*) AS issues_count,
    ROUND(count(*)*100.0/SUM(count(*)) OVER(),1) AS issues_percentage
FROM low_rating_reasons
GROUP BY issue_type 
ORDER BY issues_percentage DESC;

-- INSIGHT: Around 55% of low reviews are because of delivery issue.

--------------------------------------------------------------------------------------------------------
-- SECTION 3: DELIVERY and REVIEWS 
--------------------------------------------------------------------------------------------------------
-- 3.1 Joining order_delivery and reviews table to calculate average of reviews based on delivery status

SELECT 
	o.delivery_status,
	count(*) AS review_count,
    ROUND(AVG(r.review_score),2) AS avg_score
FROM order_delivery AS o
INNER JOIN reviews AS r
ON o.order_id = r.order_id
GROUP BY o.delivery_status
ORDER BY review_count DESC;

-- INSIGHT: Late orders receive an average rating of 2.27 stars, compared with 4.29 for early deliveries.

--------------------------------------------------------------------------------------------------------
-- 3.2 Average review score by delay days 

SELECT 
	delay_days,
    COUNT(*) AS review_count,
	ROUND(AVG(r.review_score), 2) AS avg_score
FROM order_delivery AS o
INNER JOIN reviews AS r
ON o.order_id = r.order_id
GROUP BY delay_days
ORDER BY avg_score DESC;

-- INSIGHT: Review score drops from 3.29 stars for 1-3 days delay to 1.72 stars for 15+ days
