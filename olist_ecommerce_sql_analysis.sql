CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat NUMERIC(10, 6),
    geolocation_lng NUMERIC(10, 6),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INTEGER,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(10, 2),
    freight_value NUMERIC(10, 2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INTEGER,
    payment_type VARCHAR(50),
    payment_installments INTEGER,
    payment_value NUMERIC(10, 2)
);

CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g NUMERIC(10, 2),
    product_length_cm NUMERIC(10, 2),
    product_height_cm NUMERIC(10, 2),
    product_width_cm NUMERIC(10, 2)
);

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

CREATE TABLE category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);

select count(*) from customers;

------Verifying all tables-----

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;

----SQL practice tasks

-- Q12. Display the total number of orders.

SELECT COUNT(*) AS total_orders FROM orders;


-- Q13. Display total customer records and total unique customers.

SELECT COUNT(*) AS total_customer_records, COUNT(DISTINCT customer_unique_id) 
AS unique_customers FROM customers;


-- Q14. Count orders by order_status.

SELECT order_status, COUNT(*) AS total_orders FROM orders
GROUP BY order_status ORDER BY total_orders DESC;


-- Q15. Calculate product sales value.

SELECT SUM(price) AS total_product_sales FROM order_items;


-- Q16. Calculate total freight value.

SELECT SUM(freight_value) AS total_freight FROM order_items;


-- Q17. Find the top 10 product categories with the highest sales value.

SELECT ct.product_category_name_english, ROUND(SUM(oi.price)::numeric, 2) 
AS total_sales FROM order_items oi JOIN products p ON oi.product_id = p.product_id
JOIN category_translation ct ON p.product_category_name = ct.product_category_name
GROUP BY ct.product_category_name_english ORDER BY total_sales DESC LIMIT 10;


-- Q18. Calculate monthly order count.

SELECT DATE_TRUNC('month', order_purchase_timestamp) AS order_month, 
COUNT(*) AS total_orders FROM orders GROUP BY order_month ORDER BY order_month;


-- Q19. Find the most frequently used payment type.

SELECT payment_type, COUNT(*) AS total_payments FROM order_payments
GROUP BY payment_type ORDER BY total_payments DESC LIMIT 1;


-- Q20. Calculate payment value by payment type.

SELECT payment_type, ROUND(SUM(payment_value)::numeric, 2) AS total_payment_value
FROM order_payments GROUP BY payment_type ORDER BY total_payment_value DESC;


-- Q21. Calculate average review score for each product category.

WITH order_categories AS (SELECT DISTINCT oi.order_id, p.product_category_name
FROM order_items oi JOIN products p ON oi.product_id = p.product_id)
SELECT ct.product_category_name_english,
ROUND(AVG(r.review_score)::numeric, 2) AS average_review_score
FROM order_categories oc
JOIN order_reviews r ON oc.order_id = r.order_id
JOIN category_translation ct ON oc.product_category_name = ct.product_category_name
GROUP BY ct.product_category_name_english
ORDER BY average_review_score DESC;


-- Q22. Find customers who placed more than one order.

SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_orders DESC;


-- Q23. Calculate average delivery time in days for delivered orders.

SELECT ROUND(AVG( EXTRACT(EPOCH FROM (order_delivered_customer_date - 
order_purchase_timestamp)) / 86400)::numeric, 2)
AS average_delivery_days FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;


-- Q24. Count orders delivered later than the estimated delivery date.

SELECT COUNT(*) AS late_delivered_orders
FROM orders WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
AND order_delivered_customer_date > order_estimated_delivery_date;


-- Q25. Find the top 10 sellers by item sales value.

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(SUM(oi.price)::numeric, 2) AS total_sales
FROM sellers s
JOIN order_items oi ON s.seller_id = oi.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_sales DESC
LIMIT 10;

-----Cleaning Data-------

SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;

-----SQL Analysis-----

SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_customers FROM customers;
SELECT COUNT(*) AS total_products FROM products;
SELECT COUNT(*) AS total_sellers FROM sellers;
SELECT COUNT(*) AS total_order_items FROM order_items;
SELECT COUNT(*) AS total_payment_records FROM order_payments;
SELECT COUNT(*) AS total_reviews FROM order_reviews;
SELECT COUNT(*) AS total_sales FROM order_items;
SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    SUM(price) AS total_sales
FROM order_items; "total sales value in numeric and contain valid values"

SELECT avg(price) as average_price from order_items; "Average order item price"

SELECT sum(freight_value) as total_freight from order_items; "Total freight charges"

SELECT SUM(price + freight_value) AS total_revenue FROM order_items; "total revenue including freight"

SELECT order_status, COUNT(*) AS total_orders FROM orders
GROUP BY order_status ORDER BY total_orders DESC; "orders by status"

SELECT order_status, COUNT(*) AS total_orders FROM orders
GROUP BY order_status ORDER BY order_status; "verify order status counts"

SELECT ROUND(COUNT(*) FILTER (WHERE order_status = 'delivered') * 100.0/ COUNT(*), 2)
AS delivered_percentage FROM orders; "Calculate delivered orders persentage"

SELECT ROUND(AVG(review_score), 2) AS average_review_score FROM order_reviews; "Avg review score"

SELECT payment_type, COUNT(*) AS total_payments FROM order_payments
GROUP BY payment_type ORDER BY total_payments DESC; "Payment methods"