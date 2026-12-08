-- Q1. Monthly revenue and month-over-month growth (CTE, LAG)
WITH monthly AS (
    SELECT strftime('%Y-%m', order_date) AS month, SUM(total) AS revenue
    FROM v_order_totals
    GROUP BY month
)
SELECT month, revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly
ORDER BY month;

-- Q2. Top 2 products by revenue in each category (DENSE_RANK, PARTITION BY)
WITH sales AS (
    SELECT p.category, p.name, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id AND o.status = 'Delivered'
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id, p.name
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM sales
)
SELECT category, name, revenue, rnk FROM ranked
WHERE rnk <= 2
ORDER BY category, rnk;

-- Q3. Top 10 customers by lifetime spend
SELECT c.customer_id, c.name, c.city, COUNT(*) AS orders, SUM(t.total) AS spend
FROM v_order_totals t
JOIN customers c ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.name, c.city
ORDER BY spend DESC
LIMIT 10;

-- Q4. Customers who never placed an order (anti-join)
SELECT c.customer_id, c.name, c.signup_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Q5. Cancellation and return rate by city (conditional aggregation)
SELECT c.city, COUNT(*) AS orders,
       ROUND(100.0 * SUM(o.status = 'Cancelled') / COUNT(*), 1) AS cancel_pct,
       ROUND(100.0 * SUM(o.status = 'Returned')  / COUNT(*), 1) AS return_pct
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY cancel_pct DESC;

-- Q6. Customer segments by recency, frequency, monetary value (NTILE, CASE)
WITH rfm AS (
    SELECT customer_id, MAX(order_date) AS last_order,
           COUNT(*) AS frequency, SUM(total) AS monetary
    FROM v_order_totals
    GROUP BY customer_id
),
scored AS (
    SELECT *,
           NTILE(4) OVER (ORDER BY last_order) AS r,
           NTILE(4) OVER (ORDER BY frequency)  AS f,
           NTILE(4) OVER (ORDER BY monetary)   AS m
    FROM rfm
)
SELECT CASE
           WHEN r >= 3 AND f >= 3 AND m >= 3 THEN 'Champions'
           WHEN r <= 2 AND m >= 3            THEN 'At Risk'
           WHEN r >= 3                       THEN 'Recent'
           ELSE 'Others'
       END AS segment,
       COUNT(*) AS customers, ROUND(AVG(monetary)) AS avg_spend
FROM scored
GROUP BY segment
ORDER BY avg_spend DESC;

-- Q7. Running revenue total (window frame)
WITH daily AS (
    SELECT order_date, SUM(total) AS revenue
    FROM v_order_totals
    GROUP BY order_date
)
SELECT order_date, revenue,
       SUM(revenue) OVER (ORDER BY order_date
                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM daily
ORDER BY order_date;

-- Q8. Products most often bought together (self-join)
SELECT p1.name AS product_a, p2.name AS product_b, COUNT(*) AS times_together
FROM order_items a
JOIN order_items b ON a.order_id = b.order_id AND a.product_id < b.product_id
JOIN orders o      ON o.order_id = a.order_id AND o.status = 'Delivered'
JOIN products p1   ON p1.product_id = a.product_id
JOIN products p2   ON p2.product_id = b.product_id
GROUP BY a.product_id, b.product_id, p1.name, p2.name
ORDER BY times_together DESC, product_a, product_b
LIMIT 5;
