-- Q3: Which product categories bring the most revenue, and which make customers unhappy?
--  How do categories compare on revenue and average rating, and which high-revenue categories have low ratings?
------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Tables needed: order_items(price),products(category),reviews(ratings),translation(english name) and orders(to exclude cancelled orders)
-- Can not join the order_items(price) and reviews(reviews) table, because if an order has 2 reviews, two rows have same order_id, that would double the revenue. 
-- step 1: So get the revenue data per category separately (Tables needed:order_items(price),products(category),orders(to exclude cancelled orders)) 
-- STEP 2: Calculate one order per category 
-- step 3: Calculate the rating per category separately  
-- step 4: Combine both revenue and ratings (check translation(english name))
------------------------------------------------------------------------------------------------------
USE olist;
------------------------------------------------------------------------------------------------------

SELECT DISTINCT order_status  FROM orders; -- To use in the below query

WITH category_revenue AS (
	SELECT
		p.product_category_name,
        COUNT(DISTINCT ot.order_id) AS num_orders,
        SUM(ot.price) AS product_revenue
	FROM order_items AS ot
    JOIN products AS p
    ON ot.product_id = p.product_id
    JOIN orders AS o
    ON o.order_id = ot.order_id
    WHERE o.order_status NOT IN ('unavailable','canceled')  -- olist dont get revenue from these orders
    GROUP BY p.product_category_name
),
-- One row per order and category (DISTINCT), so orders with several items of the same category count only once in the category rating
order_category AS (
	SELECT 
		DISTINCT ot.order_id, p.product_category_name
	FROM order_items AS ot
    JOIN products as p
	ON p.product_id = ot.product_id 
),
category_rating AS (
	SELECT
		oc.product_category_name,
        ROUND(AVG(r.review_score),2) AS category_avg_rating
	FROM reviews AS r
	JOIN order_category AS oc
    ON r.order_id = oc.order_id
    JOIN orders AS o
    ON o.order_id = oc.order_id
    WHERE o.order_status NOT IN ('unavailable','canceled')
    GROUP BY oc.product_category_name
)
SELECT 
	t.product_category_name_english,
    cr.num_orders,
    cr.product_revenue,
    cra.category_avg_rating
FROM category_revenue AS cr
JOIN category_rating AS cra
ON cr.product_category_name = cra.product_category_name
JOIN translation AS t
ON cra.product_category_name = t.product_category_name
WHERE cr.num_orders >= 100  -- To avoid small quantity categories
ORDER BY cr.product_revenue DESC ;  

        

