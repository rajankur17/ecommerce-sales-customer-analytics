/*
DATA QUALITY OBSERVATIONS

1. Missing values were identified in selected customer,
   product and sales columns.
2. Customer and product primary keys were checked for uniqueness.
3. Duplicate order-product combinations were checked.
4. Missing order dates were retained as NULL and excluded
   from date-dependent analysis.
5. Sales amount NULL values were checked.
*/


-- 1. Overall dataset statistics
SELECT
    COUNT(*) AS total_sales_records,
    COUNT(DISTINCT order_number) AS total_orders,
    COUNT(DISTINCT customer_key) AS unique_customers,
    COUNT(DISTINCT product_key) AS unique_products,
    SUM(sales_amount) AS total_revenue,
    SUM(quantity) AS total_quantity
FROM fact_sales;

-- 2. Check duplicate primary keys

SELECT customer_key, count(*)
FROM dim_customers
group by customer_key
having count(*) > 1;

SELECT count(*) null_customers_gender
FROM dim_customers
where gender is null;

SELECT product_key, count(*)
FROM dim_products
group by product_key
having count(*) > 1;

-- to check duplicate order records
select order_number,product_key,count(*)
from fact_sales
group by order_number, product_key
having count(*) > 1;

-- to check nulls 
SELECT
    COUNT(*) FILTER (WHERE order_date IS NULL)
        AS missing_order_dates,
    COUNT(*) FILTER (WHERE shipping_date IS NULL)
        AS missing_shipping_dates,
    COUNT(*) FILTER (WHERE sales_amount IS NULL)
        AS missing_sales_amount
FROM fact_sales;

SELECT
    COUNT(*) FILTER (WHERE country IS NULL)
        AS missing_country,
    COUNT(*) FILTER (WHERE gender IS NULL)
        AS missing_gender,
    COUNT(*) FILTER (WHERE birthdate IS NULL)
        AS missing_birthdate
FROM dim_customers;

SELECT
    COUNT(*) FILTER (WHERE category IS NULL)
        AS missing_category,
    COUNT(*) FILTER (WHERE subcategory IS NULL)
        AS missing_subcategory,
    COUNT(*) FILTER (WHERE product_line IS NULL)
        AS missing_product_line
FROM dim_products;

select order_number,quantity,price,sales_amount
from fact_sales
where sales_amount is null

select order_number,product_key, customer_key,shipping_date,due_date,sales_amount
from fact_sales
where order_date is null

SELECT
    COUNT(*) AS total_missing_dates,
    COUNT(shipping_date) AS available_shipping_dates,
    COUNT(due_date) AS available_due_dates,
    COUNT(sales_amount) AS available_sales_amounts
FROM fact_sales
WHERE order_date IS NULL;
