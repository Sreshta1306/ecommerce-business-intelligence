
-- =====================================================
-- PROJECT: ECOMMERCE BUSINESS INTELLIGENCE
-- PHASE 6: SALES BUSINESS ANALYSIS
-- Database: EcommerceDB.db
-- Tool: SQLite
-- =====================================================


-- 1. TOTAL REVENUE
-- Business Question: How much payment value was recorded?

SELECT
    ROUND(SUM(payment_value), 2) AS total_revenue
FROM payments;


-- 2. TOTAL ORDERS
-- Business Question: How many orders were placed?

SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM orders;


-- 3. COMPLETED ORDERS
-- Business Question: How many orders were delivered?

SELECT
    COUNT(*) AS delivered_orders
FROM orders
WHERE order_status = 'delivered';


-- 4. AVERAGE ORDER VALUE
-- Business Question: What is the average payment value per order?

SELECT
    ROUND(AVG(order_total), 2) AS average_order_value
FROM (
    SELECT
        order_id,
        SUM(payment_value) AS order_total
    FROM payments
    GROUP BY order_id
);


-- 5. MONTHLY REVENUE
-- Business Question: Which months generated the highest revenue?

SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS sales_month,
    ROUND(SUM(p.payment_value), 2) AS monthly_revenue
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY sales_month
ORDER BY sales_month;


-- 6. YEARLY REVENUE
-- Business Question: How does revenue change each year?

SELECT
    strftime('%Y', o.order_purchase_timestamp) AS sales_year,
    ROUND(SUM(p.payment_value), 2) AS yearly_revenue
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY sales_year
ORDER BY sales_year;


-- 7. TOP 10 BEST-SELLING PRODUCTS
-- Business Question: Which products have the highest sales volume?

SELECT
    oi.product_id,
    COUNT(*) AS units_sold,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY oi.product_id
ORDER BY units_sold DESC
LIMIT 10;


-- 8. PRODUCT CATEGORY PERFORMANCE
-- Business Question: Which product categories generate the most revenue?

SELECT
    p.product_category_name,
    COUNT(oi.order_item_id) AS units_sold,
    ROUND(SUM(oi.price), 2) AS category_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY p.product_category_name
ORDER BY category_revenue DESC
LIMIT 15;


-- 9. PAYMENT METHOD ANALYSIS
-- Business Question: Which payment methods are most popular?

SELECT
    payment_type,
    COUNT(*) AS payment_transactions,
    ROUND(SUM(payment_value), 2) AS total_payment
FROM payments
GROUP BY payment_type
ORDER BY total_payment DESC;


-- 10. ORDER STATUS ANALYSIS
-- Business Question: What is the distribution of order statuses?

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders), 2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- 11. MONTHLY ORDER VOLUME
-- Business Question: How many orders are placed each month?

SELECT
    strftime('%Y-%m', order_purchase_timestamp) AS sales_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY sales_month
ORDER BY sales_month;


-- 12. REVENUE BY PRODUCT CATEGORY
-- Business Question: What is the contribution of each category?

SELECT
    p.product_category_name,
    ROUND(SUM(oi.price), 2) AS category_revenue,
    ROUND(
        SUM(oi.price) * 100.0 /
        (SELECT SUM(price) FROM order_items), 2
    ) AS revenue_percentage
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY p.product_category_name
ORDER BY category_revenue DESC;
