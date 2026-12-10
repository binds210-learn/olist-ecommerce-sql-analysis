-- Q4. Concentrating on severe_late_order causes.
USE olist;
-- Where is this severe late order delivery happening
-- CITY
SELECT c.customer_city,COUNT(DISTINCT s.order_id) AS city_late_counts
FROM severe_late_order as s
JOIN customers as c
ON s.customer_id = c.customer_id
GROUP BY c.customer_city
ORDER BY city_late_counts DESC
LIMIT 10;

-- STATE
SELECT st.state_name,COUNT(DISTINCT s.order_id) AS state_late_counts
FROM severe_late_order as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN state as st
ON st.state_code = c.customer_state
GROUP BY st.state_name
ORDER BY state_late_counts DESC
LIMIT 10;

-- REGION
SELECT st.region,COUNT(DISTINCT s.order_id) AS region_late_counts
FROM severe_late_order as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN state as st
ON st.state_code = c.customer_state
GROUP BY st.region
ORDER BY region_late_counts DESC;