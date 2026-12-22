/*
SALES ANALYSIS OBSERVATIONS

1. Overall revenue, quantity sold and total orders were calculated.
2. Yearly and monthly sales trends were analyzed.
3. Country-wise revenue contribution was evaluated.
4. Product category performance was compared.
5. Top 10 products were identified based on revenue.
6. Month-over-month revenue growth was calculated.
7. Bikes emerged as the highest-revenue product category.
8. The overall top 10 product ranking is dominated by Bikes.
*/

-- REVENUE AND SALES PERFORMANCE

SELECT
    SUM(sales_amount) AS total_revenue,
    SUM(quantity) AS total_quantity_sold,
    COUNT(DISTINCT order_number) AS total_orders
FROM fact_sales;

--Yearly revenue analysis
SELECT
    EXTRACT(YEAR FROM order_date) AS sales_year,
    SUM(sales_amount) AS total_revenue,
    SUM(quantity) AS total_quantity,
    COUNT(DISTINCT order_number) AS total_orders
FROM fact_sales
WHERE order_date IS NOT NULL
GROUP BY EXTRACT(YEAR FROM order_date)
ORDER BY sales_year;

--Monthly revenue analysis
SELECT
    TO_CHAR(DATE_TRUNC('month', order_date), 'Mon YYYY') AS sales_month,
    SUM(sales_amount) AS total_revenue,
    SUM(quantity) AS total_quantity,
    COUNT(DISTINCT order_number) AS total_orders
FROM fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY DATE_TRUNC('month', order_date);

--REVENUE AND SALES PERFORMANCE BY COUNTRY
SELECT
    dc.country,
    SUM(fs.sales_amount) AS total_revenue,
    SUM(fs.quantity) AS total_quantity,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM fact_sales fs
INNER JOIN dim_customers dc
    ON fs.customer_key = dc.customer_key
GROUP BY dc.country
ORDER BY total_revenue DESC;

-- REVENUE BY PRODUCT CATEGORY
SELECT
    dp.category,
    SUM(fs.sales_amount) AS total_revenue,
    SUM(fs.quantity) AS total_quantity,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM fact_sales fs
INNER JOIN dim_products dp
    ON fs.product_key = dp.product_key
GROUP BY dp.category
ORDER BY total_revenue DESC;

-- TOP 10 PRODUCTS BY REVENUE
SELECT
    dp.product_name,
    dp.category,
    SUM(fs.sales_amount) AS total_revenue,
    SUM(fs.quantity) AS total_quantity,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM fact_sales fs
INNER JOIN dim_products dp
    ON fs.product_key = dp.product_key
GROUP BY
    dp.product_name,
    dp.category
ORDER BY total_revenue DESC
LIMIT 10;

-- MOM ANALYSIS
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date) AS sales_month,
        SUM(sales_amount) AS total_revenue
    FROM fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE_TRUNC('month', order_date)
),

monthly_comparison AS (
    SELECT
        sales_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_sales
)

SELECT
    TO_CHAR(sales_month, 'Mon YYYY') AS sales_month,
    total_revenue,
    previous_month_revenue,
    ROUND(
        (total_revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0),
        2
    ) AS revenue_growth_percentage
FROM monthly_comparison
ORDER BY sales_month;