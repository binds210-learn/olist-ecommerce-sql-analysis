-- Q2: Which regions and states have the biggest delivery problems?
-- How do delivery time, late-delivery rate and average rating differ across Brazil's regions and states?
------------------------------------------------------------------------------------------------------
USE olist;
------------------------------------------------------------------------------------------------------
-- Joining customers,order_delivery,reviews,state tables to check late delivery with low ratings by state 

SELECT s.state_name,s.region,
	COUNT(DISTINCT o.order_id) AS num_orders,
    ROUND(AVG(o.delivery_days),1) AS avg_delivery_days,
    ROUND(AVG(r.review_score),2) AS avg_rating,
    ROUND(AVG(o.delivery_delay > 0)*100,1) AS late_delivery_percent 
FROM customers AS c
JOIN order_delivery AS o
ON c.customer_id = o.customer_id
JOIN reviews AS r
ON o.order_id = r.order_id
JOIN state AS s
ON c.customer_state = s.state_code
GROUP BY s.state_name,s.region
HAVING COUNT(DISTINCT o.order_id) >= 100 -- To leave out tiny states
ORDER BY avg_rating,late_delivery_percent DESC;

-- INSIGHT:
-- States with more late deliveries have lower ratings. Alagoas (20.9% late) and Maranhao (17% late) have the lowest rating of 3.84.
-- Amazonas has the longest delivery (26 days) but only 2.8% late orders, so its rating is still high (4.22).
-- Sao Paulo is the best state: fastest delivery (8.7 days), only 4.4% late and the highest rating (4.25).
-- Rio de Janeiro is the second-biggest market, but 11.9% of its orders are late and its rating is low (3.96).

------------------------------------------------------------------------------------------------------
-- Joining customers,order_delivery,reviews,state tables to check late delivery with low ratings by region
 
SELECT s.region,
	COUNT(DISTINCT o.order_id) AS num_orders,
    ROUND(AVG(o.delivery_days),1) AS avg_delivery_days,
    ROUND(AVG(r.review_score),2) AS avg_rating,
    ROUND(AVG(o.delivery_delay > 0)*100,1) AS late_delivery_percent 
FROM customers AS c
JOIN order_delivery AS o
ON c.customer_id = o.customer_id
JOIN reviews AS r
ON o.order_id = r.order_id
JOIN state AS s
ON c.customer_state = s.state_code
GROUP BY s.region
HAVING COUNT(DISTINCT o.order_id) >= 100 -- To leave out tiny regions
ORDER BY avg_rating,late_delivery_percent DESC;

-- INSIGHT:
-- The Northeast has the most late deliveries (12.5%) and the lowest rating (3.97).
-- The North waits longest (22.5 days) but has a better rating (4.03) because fewer orders are late (8.3%).
-- The Southeast and South have the fastest delivery and the best ratings (about 4.2).