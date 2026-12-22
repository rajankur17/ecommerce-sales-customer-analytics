/*
RFM CUSTOMER SEGMENTATION ANALYSIS

1. Calculated customer recency using the latest available order date.
2. Calculated purchase frequency using distinct order numbers.
3. Calculated monetary value using total customer sales.
4. Combined Recency, Frequency and Monetary metrics.
5. Assigned RFM scores on a scale of 1 to 5.
6. Created combined RFM customer scores.
7. Classified customers into four segments:
   - Champions
   - Loyal Customers
   - Potential Loyalists
   - Others
8. Calculated customer count for each segment.
9. Evaluated revenue contribution by customer segment.
10. Calculated average customer value for each segment.

OBJECTIVE:
To understand customer purchasing behaviour and identify
customer segments based on recency, frequency and monetary value.

NOTE:
Customers without valid order dates are excluded from
date-dependent RFM calculations.
*/


-- RECENCY OF EVERY CUSTOMER
CREATE or replace VIEW finals AS
with k as (select customer_key,
       order_date,
	   row_number() over (partition by customer_key order by order_date desc nulls last),
       (SELECT
       MAX(order_date) AS latest_order_date
       FROM fact_sales
       WHERE order_date IS NOT NULL) + 1 latest_order_date
from fact_sales
where order_date is not null),

g as (select k.customer_key,
       k.order_date last_purchase_date,
	   latest_order_date
from k
where k.row_number = 1),

recency as (select g.customer_key,
       g.last_purchase_date,
	   (g.latest_order_date - g.last_purchase_date) recency_days
from g),
-- FREQUENCY
frequency as (Select customer_key,
       count(distinct(order_number)) frequency
from fact_sales
group by customer_key),
-- MONETARY
monetary as (select customer_key,
       sum(sales_amount) monetary
from fact_sales
group by customer_key),

-- COMBINED TABLE OF RFM
z as (select recency.customer_key,
       recency.recency_days,
	   frequency.frequency,
	   monetary.monetary
from recency
inner join frequency
on recency.customer_key = frequency.customer_key
inner join monetary
on monetary.customer_key = frequency.customer_key),

--RECENCY, FREQUENCY, MONETARY SCORES
distinct_frequency AS (
    SELECT DISTINCT frequency
    FROM z
),
frequency_ranks AS (
    SELECT frequency,
           DENSE_RANK() OVER (ORDER BY frequency) AS ranks
    FROM distinct_frequency
),
dd as (SELECT frequency,
       ranks,
       NTILE(5) OVER (ORDER BY ranks) AS frequency_score
FROM frequency_ranks),

distinct_monetary AS (
    SELECT DISTINCT monetary
    FROM z
),
monetary_ranks AS (
    SELECT monetary,
           DENSE_RANK() OVER (ORDER BY monetary) AS ranks
    FROM distinct_monetary
),
gg as (SELECT monetary,
       ranks,
       NTILE(5) OVER (ORDER BY ranks) AS monetary_score
FROM monetary_ranks),

ff as (select z.*,
       dd.frequency_score,
	   gg.monetary_score,
	   ntile(5) over (order by recency_days desc) recency_score
from z
inner join dd
on z.frequency = dd.frequency
inner join gg
on gg.monetary = z.monetary),

ll as (select *,
	   CONCAT(recency_score, frequency_score, monetary_score) AS rfm_score
from ff)


select *,
       case
	    when recency_score >= 4 and frequency_score >= 4 and monetary_score >= 2 then 'Champions'
		when recency_score >= 3 and frequency_score >= 4 then 'Loyal Customers'
		when recency_score >= 4 and frequency_score <= 2 then 'Potential Loyalists'
		else 'others'
	   end as Customer_segmentation
from ll;

-- COUNT OF CUSTOMERS BASED ON SEGMENT
select customer_segmentation,
       count(*) total_customers
from finals
group by customer_segmentation
order by total_customers;

-- MONETARY VALUE BY SEGMENT
select customer_segmentation,
       sum(monetary) total_revenue
from finals
group by customer_segmentation
order by total_revenue;

-- AVERAGE CUSTOMER VALUE PER SEGMENT
select customer_segmentation,
       round(avg(monetary),1) avg_customer_value
from finals
group by customer_segmentation
order by avg_customer_value;












