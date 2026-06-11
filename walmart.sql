SELECT * 
FROM walmart;


---- 
SELECT COUNT(*)
FROM walmart;

SELECT 
    payment_method,
    COUNT(*)
FROM walmart
GROUP BY payment_method;

SELECT COUNT(DISTINCT Branch)
FROM walmart;

SELECT MIN(quantity)
From walmart;


-- Business Problems
-- Q.1 Find different payment method and number of transactions, number of qty sold

SELECT 
    payment_method,
    COUNT(*) as no_payments,
    SUM(quantity) as no_qty_sold
FROM walmart
GROUP BY payment_method;

-- Project Question 2
-- Identify the highest-rated category in each branch, displaying the branch, category
-- AVG RATING

SELECT *
FROM 
(   SELECT 
        branch,
        category,
        AVG(rating) as avg_rating,
        RANK() OVER(PARTITION BY branch ORDER BY AVG(rating) DESC) as rank
    FROM walmart
    GROUP BY branch, category
)
WHERE rank = 1;


-- Q.3 Identify the businest day for each branch based on the number of transactions

SELECT *
FROM
    (SELECT 
        branch,
        TO_CHAR(TO_DATE(date, 'DD/MM/YY'), 'Day') as day_name,
        COUNT(*) as no_transactions,
        RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) as rank
    FROM walmart
    GROUP BY branch, day_name
)
WHERE rank = 1;


-- Q.4 Calculate the total quantity of items sold per payment method. LIst payment_method

SELECT 
    payment_method,
    SUM(quantity) as no_qty_sold
FROM walmart
GROUP BY payment_method;

-- Q.5 Determine the average, minimum, and maximum rating of products for each city city. List the city, average_rating, min_rating and max_rating

SELECT 
    city, 
    category,
    MIN(rating) as min_rating,
    MAX(rating) as max_rating,
    AVG(rating) as avg_rating
FROM walmart
GROUP BY city, category

-- Q.6 
-- Calculate the total profit for each category by considering total_profit as (unit_price * quantity * profit_margin)
-- List Category and total_profit, ordered from highest to lowest profit

SELECT
    category,
    SUM(total) as total_revenue,
    SUM(total * profit_margin) as profit
FROM walmart
Group by category;

-- Q.7 
-- Determine the most common payment method for each Branch. Display Branch and the preferred payment method.ACCESS

WITH cte
AS 
(SELECT 
    branch,
    payment_method,
    COUNT(*) as total_trans,
    RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) as rank
FROM walmart
GROUP BY branch, payment_method
)
SELECT *
FROM CTE
WHERE rank = 1;

-- Q.8
-- Categorize sales into 3 group MORNING, AFTERNOON, EVENING
-- Find out which of the shift and number of invoices

SELECT
    branch,
CASE 
        WHEN EXTRACT (HOUR FROM (time::time)) < 12 THEN 'Morning'
        WHEN EXTRACT (HOUR FROM (time::time)) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END day_time,
    COUNT(*) AS number_of_sales
FROM walmart
GROUP BY 1,2
ORDER BY 1,3 DESC


-- Q.9
-- Identify 5 branch with highest decrease ratio in revenue compare to last year(current year 2023 and last year 2022)

WITH revenue_2022 AS (
    SELECT 
        branch, 
        SUM(total) AS revenue
    FROM walmart
    WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2022
    GROUP BY branch
),
revenue_2023 AS (
    SELECT 
        branch, 
        SUM(total) AS revenue
    FROM walmart
    WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2023
    GROUP BY branch
)
SELECT 
    ls.branch,
    ls.revenue AS revenue_2022,
    cs.revenue AS revenue_2023,
    ROUND((ls.revenue - cs.revenue)::numeric/ls.revenue::numeric * 100, 2) AS revenue_dec_ratio
FROM revenue_2022 AS ls
JOIN 
    revenue_2023 AS cs ON ls.branch = cs.branch
WHERE 
    ls.revenue > cs.revenue
ORDER BY 4 DESC
LIMIT 5