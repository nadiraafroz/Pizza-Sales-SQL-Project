-- ===================================================
-- Pizza Sales Analysis - Combined SQL Script
-- ===================================================

-- ============================
-- 1) Retrieve the total number of orders placed.
-- ============================
SELECT 
    COUNT(order_id) AS total_orders
FROM
    orders;

-- ============================
-- 2) Calculate the total revenue generated from pizza sales.
-- ============================
SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price),
            2) AS total_sales
FROM
    order_details
        JOIN
    pizzas ON order_details.pizza_id = pizzas.pizza_id;


-- ============================
-- 3) Identify the highest-priced pizza.
-- ============================
SELECT 
    pizza_types.name AS pizza_name,
    pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 1;

-- ============================
-- 4) Identify the most common pizza size ordered.
-- ============================
SELECT 
    pizzas.size,
    SUM(order_details.quantity) AS order_count
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY order_count DESC
LIMIT 1;

-- ============================
-- 5) List the top 5 most ordered pizza types along with their quantities.
-- ============================
-- Assumes pizzas.name is the pizza type/name
SELECT 
    pizza_types.name, SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.name
ORDER BY quantity DESC
LIMIT 5;


-- ============================
-- 6) Join the necessary tables to find the total quantity of each pizza category ordered.
-- ============================
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS total_quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY total_quantity DESC;


-- ============================
-- 7) Determine the distribution of orders by hour of the day.
-- ============================.
SELECT 
    HOUR(order_time) AS hour_of_day, COUNT(order_id) AS order_count
FROM
    orders
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- ============================
-- 8) Join relevant tables to find the category-wise distribution of pizzas.
-- ============================
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS total_pizzas_ordered,
    COUNT(DISTINCT pizzas.pizza_id) AS distinct_pizza_types
FROM pizza_types
JOIN pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
LEFT JOIN order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY total_pizzas_ordered DESC;

-- ============================
-- 9) Group the orders by date and calculate the average number of pizzas ordered per day.
-- ============================
-- Uses subquery to compute daily totals then averages
SELECT 
    ROUND(AVG(quantity),0) as avg_pizzas_per_day
FROM
    (SELECT 
        orders.order_date, SUM(order_details.quantity) AS quantity
    FROM
        orders
    JOIN order_details ON orders.order_id = order_details.order_id
    GROUP BY orders.order_date) AS order_detail;

-- ============================
-- 10) Determine the top 3 most ordered pizza types based on revenue.
-- ============================
SELECT 
    pizza_types.name,
    SUM(pizzas.price * order_details.quantity) AS total_revenue
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
        JOIN
    pizza_types ON pizza_types.pizza_type_id = pizzas.pizza_type_id
GROUP BY pizza_types.name
ORDER BY total_revenue DESC
LIMIT 3;


-- ============================
-- 11) Calculate the percentage contribution of each pizza type to total revenue.
-- ============================
SELECT 
    pizza_types.category, 
    ROUND(
        SUM(order_details.quantity * pizzas.price) / 
        SUM(SUM(order_details.quantity * pizzas.price)) OVER() * 100, 
    2) AS revenue
FROM 
    pizza_types 
    JOIN pizzas 
        ON pizza_types.pizza_type_id = pizzas.pizza_type_id
    JOIN order_details 
        ON pizzas.pizza_id = order_details.pizza_id
GROUP BY 
    pizza_types.category 
ORDER BY 
    revenue DESC;



-- ============================
-- 12) Analyze the cumulative revenue generated over time.
-- ============================
-- Cumulative revenue by date (date-level granularity)
SELECT 
    order_date,
    SUM(revenue) OVER (ORDER BY order_date) AS cumulative_revenue
FROM
    (
        SELECT 
            orders.order_date,
            SUM(order_details.quantity * pizzas.price) AS revenue
        FROM 
            order_details
            JOIN pizzas 
                ON order_details.pizza_id = pizzas.pizza_id
            JOIN orders 
                ON orders.order_id = order_details.order_id
        GROUP BY 
            orders.order_date
    ) AS sales;


-- ============================
-- 13) Determine the top 3 most ordered pizza types based on revenue for each pizza category.
-- ============================
-- Partition by category and rank pizza types by revenue, then filter top 3 per category
SELECT 
    name,
    revenue
FROM
    (
        SELECT 
            category,
            name,
            revenue,
            RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rn
        FROM
            (
                SELECT 
                    pizza_types.category,
                    pizza_types.name,
                    SUM(order_details.quantity * pizzas.price) AS revenue
                FROM 
                    pizza_types
                    JOIN pizzas 
                        ON pizza_types.pizza_type_id = pizzas.pizza_type_id
                    JOIN order_details 
                        ON pizzas.pizza_id = order_details.pizza_id
                GROUP BY 
                    pizza_types.category, 
                    pizza_types.name
            ) AS a
    ) AS b
WHERE 
    rn <= 3;

-- ===================================================
-- END OF SCRIPT
-- ===================================================
