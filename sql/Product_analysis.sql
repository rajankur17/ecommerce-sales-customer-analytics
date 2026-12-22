/*
PRODUCT ANALYSIS

1. Analyzed revenue and sales performance across product categories.
2. Evaluated product subcategory performance.
3. Identified the top 10 products based on revenue.
4. Ranked the top 3 products within each category.
5. Calculated each product's contribution to overall revenue.
6. Identified the bottom 10 products based on revenue.

OBJECTIVE:
To identify high-performing and low-performing products,
understand category contributions and evaluate product sales trends.
*/

-- PRODUCT CATEGORY PERFORMANCE
SELECT
    dp.category,
    SUM(fs.sales_amount) AS total_revenue,
    SUM(fs.quantity) AS total_quantity_sold,
    COUNT(DISTINCT fs.order_number) AS total_orders,
    COUNT(DISTINCT dp.product_key) AS products_sold
FROM fact_sales fs
INNER JOIN dim_products dp
    ON fs.product_key = dp.product_key
GROUP BY dp.category
ORDER BY total_revenue DESC;

-- PRODUCT SUBCATEGORY PERFORMANCE
SELECT
    dp.category,
    dp.subcategory,
    SUM(fs.sales_amount) AS total_revenue,
    SUM(fs.quantity) AS total_quantity_sold,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM fact_sales fs
INNER JOIN dim_products dp
    ON fs.product_key = dp.product_key
GROUP BY
    dp.category,
    dp.subcategory
ORDER BY total_revenue DESC;

-- TOP 10 PRODUCTS BY REVENUE
SELECT
    dp.product_key,
    dp.product_name,
    dp.category,
    dp.subcategory,
    SUM(fs.sales_amount) AS total_revenue,
    SUM(fs.quantity) AS total_quantity_sold,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM fact_sales fs
INNER JOIN dim_products dp
    ON fs.product_key = dp.product_key
GROUP BY
    dp.product_key,
    dp.product_name,
    dp.category,
    dp.subcategory
ORDER BY total_revenue DESC
LIMIT 10;

-- TOP 3 PRODUCTS WITHIN EACH CATEGORY
WITH product_revenue AS (
    SELECT
        dp.product_key,
        dp.product_name,
        dp.category,
        SUM(fs.sales_amount) AS total_revenue
    FROM fact_sales fs
    INNER JOIN dim_products dp
        ON fs.product_key = dp.product_key
    GROUP BY
        dp.product_key,
        dp.product_name,
        dp.category
),

product_ranking AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY total_revenue DESC
        ) AS product_rank
    FROM product_revenue
)

SELECT
    category,
    product_name,
    total_revenue,
    product_rank
FROM product_ranking
WHERE product_rank <= 3
ORDER BY category, product_rank;

-- PRODUCT CONTRIBUTION TO TOTAL REVENUE
WITH product_revenue AS (
    SELECT
        dp.product_key,
        dp.product_name,
        dp.category,
        SUM(fs.sales_amount) AS total_revenue
    FROM fact_sales fs
    INNER JOIN dim_products dp
        ON fs.product_key = dp.product_key
    GROUP BY
        dp.product_key,
        dp.product_name,
        dp.category
)

SELECT
    product_name,
    category,
    total_revenue,
    ROUND(
        total_revenue * 100.0 /
        NULLIF(SUM(total_revenue) OVER (), 0),
        2
    ) AS revenue_contribution_percentage
FROM product_revenue
ORDER BY total_revenue DESC;

-- BOTTOM 10 PRODUCTS BY REVENUE
SELECT
    dp.product_name,
    dp.category,
    SUM(fs.sales_amount) AS total_revenue,
    SUM(fs.quantity) AS total_quantity_sold,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM fact_sales fs
INNER JOIN dim_products dp
    ON fs.product_key = dp.product_key
GROUP BY
    dp.product_key,
    dp.product_name,
    dp.category
ORDER BY total_revenue ASC
LIMIT 10;