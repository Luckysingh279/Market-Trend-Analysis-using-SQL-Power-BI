

/*
=========================================================
Database Schema Exploration
=========================================================
The following queries help understand the structure of the database:
1. Check which tables exist.
2. Explore columns of all tables.
3. Inspect specific tables like dim_customers, dim_products, and fact_sales to see column names, data types, and structure.
This is useful before writing queries for analytics or building reports.
===============================================================================================================================
*/
-- List all tables present in the current database
select * from INFORMATION_SCHEMA.tables;

-- List all columns for all tables in the current database
select * from INFORMATION_SCHEMA.columns;

-- List columns for a specific table: dim_customers
select * from INFORMATION_SCHEMA.columns
where TABLE_NAME = 'dim_customers';

-- List columns for a specific table: dim_products
select * from INFORMATION_SCHEMA.columns
where TABLE_NAME = 'dim_products';

-- List columns for a specific table: fact_sales
select * from INFORMATION_SCHEMA.columns
where TABLE_NAME = 'fact_sales';


USE data_warehouse;

/* 
===============================================================
   Dimension Analysis
===============================================================
   Purpose:
       This script provides a comprehensive analysis of dimension tables
       including distinct values, counts, null checks, and frequency distribution.

   Tables analyzed:
       - dim_customers
       - dim_products
================================================================= 
*/

/*
----------------------------------
1. Customers Dimension Analysis
-----------------------------------
*/

-- List distinct countries 
SELECT DISTINCT country
FROM gold.dim_customers
ORDER BY country;

--  Count of unique countries 
SELECT COUNT(DISTINCT country) AS total_countries
FROM gold.dim_customers;

-- Check for missing values in key columns 
SELECT 
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END) AS null_countries,
    SUM(CASE WHEN first_name IS NULL THEN 1 ELSE 0 END) AS null_first_names,
    SUM(CASE WHEN last_name IS NULL THEN 1 ELSE 0 END) AS null_last_names
FROM gold.dim_customers;

/* 
---------------------------------
2️. Products Dimension Analysis
---------------------------------- 
*/

-- List distinct categories, subcategories, and product names 
SELECT DISTINCT
    category,
    subcategory,
    product_name
FROM gold.dim_products
ORDER BY category, subcategory, product_name;

-- Count of unique categories, subcategories, and products 
SELECT 
    COUNT(DISTINCT category) AS total_categories,
    COUNT(DISTINCT subcategory) AS total_subcategories,
    COUNT(DISTINCT product_name) AS total_products
FROM gold.dim_products;

-- Check for missing/null values in key product columns */
SELECT 
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS null_category,
    SUM(CASE WHEN subcategory IS NULL THEN 1 ELSE 0 END) AS null_subcategory,
    SUM(CASE WHEN product_name IS NULL THEN 1 ELSE 0 END) AS null_product_name
FROM gold.dim_products;

-- Frequency: Number of products per category and subcategory */
SELECT 
    category,
    subcategory,
    COUNT(product_name) AS products_count
FROM gold.dim_products
GROUP BY category, subcategory
ORDER BY category, subcategory;




/* 
  ============================================================
   Datetime Analysis
   ============================================================
   Purpose: Analyze date-related information in fact and dimension tables
            to understand order timelines and customer age ranges
   ============================================================ 
*/

/* 
-------------------------
   Fact Sales Table - Order Date Range
------------------------- 
*/
select 
    min(order_date) as first_date,    -- earliest order date
    max(order_date) as last_date,     -- latest order date
    datediff(year, min(order_date), max(order_date)) as range_years  -- span in years
from gold.fact_sales;

/* 
-------------------------
   Dim Customers Table - Customer Birthdate Range
------------------------- 
*/
select 
    min(birthdate) as oldest_customer,  -- earliest birthdate
    datediff(year, min(birthdate), getdate()) as oldest_age,  -- oldest age
    max(birthdate) as youngest_customer, -- latest birthdate
    datediff(year, max(birthdate), getdate()) as youngest_age -- youngest age
from gold.dim_customers;






/* 
  ============================================================
   Measures Exploration
   ============================================================
   Purpose: Analyze key business metrics from fact and dimension tables
            including sales, orders, products, and customer counts
   ============================================================
*/

-- total sales
select sum(sales_amount) as total_sales 
from gold.fact_sales;

-- total number of items sold
select sum(quantity) from gold.fact_sales;

-- how many items are sold
select count(distinct product_name) as item_sold 
from gold.dim_products;


-- average selling price per category
select distinct 
	category,
	avg(cost) as average_price_product
from gold.dim_products
group by category


-- average selling price
select 
	avg(price) as average_price 
from gold.fact_sales;

-- total number of orders
select 
	count(order_number) as total_orders
from gold.fact_sales

select 
	count(distinct order_number) as total_orders
from gold.fact_sales

-- total number of products
select 
	count(distinct product_name) as total_products
from gold.dim_products


-- total number of customers
select 
	count(customer_id) as total_customers
from gold.dim_customers

-- total number of customers who have placed order
select count(distinct customer_key) as total_customers from gold.fact_sales


-- report to show all the metrics of the business
select 'Total sales' as measure_name, sum(sales_amount) as measure_value from gold.fact_sales
union all
select 'Total quantity', sum(quantity) from gold.fact_sales
union all
select 'Total Number of orders', count(distinct order_number) from gold.fact_sales
union all
select 'Total number of products', count(product_name) from gold.dim_products
union all
select 'Total number of Customers', count(customer_key) from gold.dim_customers




/* 
  ============================================================
   Magnitude Analysis
   ============================================================
   Purpose: Analyze the magnitude of business metrics across 
            customers, products, and sales.
   ============================================================ 
*/

-- Magnitude Analysis
-- total customers by country
select 
	country,
	count(customer_key) as customer_per_country
from gold.dim_customers
group by country
order by customer_per_country desc

-- total customers by gender
select 
	gender,
	count(customer_key) as customer_per_gender
from gold.dim_customers
group by gender
order by customer_per_gender desc

-- total products per category
select 
	category,
	count(product_name) as products_per_category
from gold.dim_products
group by category
order by products_per_category desc


--average cost in each category
select 
	category,
	avg(cost) as average_cost_per_category
from gold.dim_products
group by category 
order by average_cost_per_category desc


-- total revenues generated for each category
select 
	p.category,
	sum(sales_amount) as total_revenue_per_category
from gold.fact_sales f
left join gold.dim_products p
on p.product_key= f.product_key
group by p.category
order by total_revenue_per_category desc


-- total revenue generated by each customer
select 
	c.customer_key,
	concat(coalesce(c.first_name,''),' ',coalesce(c.last_name,'')) as full_name,
	sum(f.sales_amount) as revenue_per_customer
from gold.fact_sales as f
left join gold.dim_customers as c
on f.customer_key  = c.customer_key
group by c.customer_key,c.first_name,c.last_name
order by revenue_per_customer desc


-- distribution of sold items accross countries
select 
	c.country,
	sum(f.quantity) as total_sold_items
from gold.fact_sales as f
left join gold.dim_customers as c
on f.customer_key  = c.customer_key
group by c.country
order by total_sold_items desc




/* 
  ============================================================
   Top & Bottom Performers Analysis
   ============================================================
   Purpose: Identify the best and worst performing products 
            and customers based on sales and order metrics.
   ============================================================ 
*/
-- which 5 products generate the highest revenue?
select top 5
	p.product_name,
	sum(sales_amount) as total_sales_product
from gold.fact_sales as s
left join gold.dim_products as p
on s.product_key = p.product_key
group by p.product_name
order by total_sales_product desc

-- which are the top 5 worst performing products in terms of sales?
select top 5
	p.product_name,
	sum(sales_amount) as total_sales_product
from gold.fact_sales as s
left join gold.dim_products as p
on s.product_key = p.product_key
group by p.product_name
order by total_sales_product 

-- category
select top 5
	p.subcategory,
	sum(sales_amount) as total_sales_product
from gold.fact_sales as s
left join gold.dim_products as p
on s.product_key = p.product_key
group by p.subcategory
order by total_sales_product desc


select * from(
select 
	p.product_name,
	sum(s.sales_amount) as total_sales_product,
	ROW_NUMBER() over(order by sum(s.sales_amount) desc) as rank_product
from gold.fact_sales as s
left join gold.dim_products as p
on s.product_key = p.product_key
group by p.product_name
)t
where rank_product<= 5

-- the 5 customers with the fewest orders
SELECT TOP 5
    customer_key,
    full_name,
    total_orders,
    ROW_NUMBER() OVER (ORDER BY total_orders DESC) AS rank_orders
FROM (
    SELECT
        c.customer_key,
        CONCAT(COALESCE(c.first_name, ''), ' ', COALESCE(c.last_name, '')) AS full_name,
        COUNT(DISTINCT s.order_number) AS total_orders
    FROM gold.dim_customers c
    LEFT JOIN gold.fact_sales s
        ON c.customer_key = s.customer_key
    GROUP BY c.customer_key, c.first_name, c.last_name
) AS sub
ORDER BY total_orders;

-- the 5 customers with the highest orders
select * from(
	select
		customer_key,
		full_name,
		total_orders,
		row_number() over(order by total_orders desc) as rank_customer_orders
	from(
		select
			c.customer_key,
			CONCAT(COALESCE(c.first_name, ''), ' ', COALESCE(c.last_name, '')) AS full_name,
			count(s.order_number) as total_orders
		from gold.fact_sales as s
		left join gold.dim_customers as c
		on s.customer_key = c.customer_key
		group by c.customer_key,c.first_name,c.last_name
	) t 
) ranked
where rank_customer_orders<=5
order by total_orders desc




/* 
  ============================================================
   Change Over Time Analysis
   ============================================================
   Purpose: Analyze sales trends over different time periods 
            (yearly and monthly) using aggregation and date functions.
   ============================================================ 
*/

-- sales per year

select 
	year(order_date) as order_year,
	sum(sales_amount) as total_sales,
	count(distinct customer_key) as total_customers,
	sum(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by year(order_date)
order by year(order_date) 


-- sales per month
select 
	year(order_date) as order_year,
	month(order_date) as order_month,
	sum(sales_amount) as total_sales,
	count(distinct customer_key) as total_customers,
	sum(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by year(order_date),month(order_date)
order by month(order_date),year(order_date)

-- using datetrunc
select 
	DATETRUNC(month,order_date) as order_date,
	sum(sales_amount) as total_sales,
	count(distinct customer_key) as total_customers,
	sum(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by DATETRUNC(month,order_date)
order by DATETRUNC(month,order_date)




/* 
  ============================================================
   Cumulative Analysis
   ============================================================
   Purpose: Calculate running metrics over time using window 
            functions, including running totals and moving averages 
            for sales and price per month.
   ============================================================ 
*/


-- running total of sales over time
select order_date,
total_sales,
sum(total_sales) over(partition by order_date order by order_date) as running_total_sales
from(
select 
	datetrunc(month,order_date) as order_date,
	sum(sales_amount) as total_sales
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
)t

-- moving average of the price
select order_date,
total_sales,
sum(total_sales) over(partition by order_date order by order_date) as running_total_sales,
avg(avg_price) over(partition by order_date order by order_date) as running_average_price
from(
select 
	datetrunc(month,order_date) as order_date,
	sum(sales_amount) as total_sales,
	avg(price) as avg_price
from gold.fact_sales
where order_date is not null
group by datetrunc(month,order_date)
)t




/* 
  ============================================================
   Performance Analysis
   ============================================================
   Purpose: Evaluate product performance by comparing current 
            yearly sales to the average sales and previous year 
            sales. Classifies products as Above/Below Average and 
            tracks Increase/Decrease compared to prior year.
   ============================================================ 
*/
with yearly_product_sales as
(
select 
	year(f.order_date) as order_year,
	p.product_name,
	sum(f.sales_amount) as current_sales
from gold.fact_sales f
left join gold.dim_products p 
on f.product_key = p.product_key
where order_date is not null
group by 
year(f.order_date),
p.product_name
) select 
order_year,
product_name,
current_sales,
avg(current_sales) over (partition by product_name) as avg_sales,
current_sales - avg(current_sales) over (partition by product_name) as diff_avg,
case 
	when current_sales - avg(current_sales) over (partition by product_name)> 0 then 'Above Average'
	when current_sales - avg(current_sales) over (partition by product_name) < 0 then 'Below Average'
	else 'Average'
end as average_change,
lag(current_sales) over(partition by product_name order by order_year) as previous_year_sales,
current_sales - lag(current_sales) over(partition by product_name order by order_year) as py_diff,
case 
	when current_sales - lag(current_sales) over (partition by product_name order by order_year)> 0 then 'Increase'
	when current_sales - lag(current_sales) over (partition by product_name order by order_year) < 0 then 'Decrease'
	else 'No Change'
end as py_change
from yearly_product_sales
order by product_name,order_year





/*
================================================================
 Part to whole analysis

Analyze how an individual part is performing compared to the overall,
allowing us to understand which category has the greatest impact on the business
================================================================
*/

-- category of product that impacts business the most

select 
	p.category,
	sum(s.sales_amount) as total_sales,
	round(
		100.0*sum(s.sales_amount)/sum(sum(s.sales_amount)) over(),
		2
	) as percentage_o_total
from gold.fact_sales s
left join gold.dim_products p 
on s.product_key = p.product_key
group by p.category
order by percentage_o_total desc
;
-- or

with category_sales as
(
select 
category,
sum(sales_amount) as total_sales
from gold.fact_sales f
left join gold.dim_products p
on p.product_key = f.product_key
group by category)
select category,
total_sales,
sum(total_sales) over() overall_sales,
concat(round((cast(total_sales as float)/sum(cast(total_sales as float)) over() )*100,2),'%') as percentage_of_total
from category_sales
order by total_sales desc



-- contribution by product name
select top 5
	p.product_name,
	sum(sales_amount) as total_sales_per_product,
	round(
		100.0*sum(s.sales_amount)/sum(sum(s.sales_amount)) over(),
		2
	) as percentage_o_total
from gold.fact_sales s
left join gold.dim_products p 
on s.product_key = p.product_key 
group by p.product_name
order by percentage_o_total desc


-- contributions of products partitioning by category
WITH category_sales AS (
    SELECT 
        p.product_name,
        p.category,
        SUM(sales_amount) AS total_sales
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
        ON p.product_key = f.product_key
    GROUP BY p.category, p.product_name
),
ranked_sales AS (
    SELECT 
        product_name,
        category,
        total_sales,
        SUM(total_sales) OVER() AS overall_sales,
        CONCAT(
            ROUND(
                (CAST(total_sales AS FLOAT) /
                SUM(CAST(total_sales AS FLOAT)) OVER(PARTITION BY category)) * 100, 2
            ), '%'
        ) AS percentage_of_total,
        ROW_NUMBER() OVER(PARTITION BY category ORDER BY total_sales DESC) AS rnk
    FROM category_sales
)
SELECT 
    category,
    product_name,
    total_sales,
    percentage_of_total
FROM ranked_sales
WHERE rnk <= 5
ORDER BY category, total_sales DESC;




/* 
===================================================

Data Segmentation
Create new category and aggregate the data based on new category
======================================================
*/
-- segmenting products into cost ranges and counr how many products fall in each range
WITH cost_stats AS (
    SELECT
        product_name,
        cost,
        MAX(cost) OVER() AS max_cost,
        MIN(cost) OVER() AS min_cost
    FROM gold.dim_products
)
,segmented_cost as(
	SELECT
		product_name,
		cost,
		max_cost,
		CASE
			WHEN cost < 0.3 * max_cost THEN 'Bottom 30%'
			WHEN cost >= 0.3 * max_cost AND cost < 0.7 * max_cost THEN 'Between 30-70%'
			ELSE 'Above 70%'
		END AS segmented_cost
	FROM cost_stats
)
SELECT
    segmented_cost,
    COUNT(*) AS num_products,
    ROUND((100.0 * COUNT(*) / SUM(COUNT(*)) OVER()), 2) AS percentage_of_total
FROM segmented_cost
GROUP BY segmented_cost
ORDER BY segmented_cost



with cte_cost_range as(
select 
	product_key,
	product_name,
	cost,
	case
		when cost<100 then 'Below 100'
		when cost between 100 and 500 then '100-500'
		when cost between 500 and 1000 then '500-1000'
		else
			'Above 1000'
	end as cost_range
from gold.dim_products
)
select 
	cost_range,
	count(product_key) as total_products
from cte_cost_range
group by cost_range
order by total_products  desc

/*
Customers based on speding behaviour 
1) important: 12 months of history and total spent>5000
2) regular: 12 months of historu and total spent<5000
3) new: less than 12 months
*/
with cte_customer_info as (
	select 
		c.customer_key,
		sum(s.sales_amount) as total_spending,
		min(order_date) as first_order,
		max(order_date) as last_order
	from gold.dim_customers c
	left join gold.fact_sales s
	on c.customer_key = s.customer_key
	group by c.customer_key
),
cte_partition_info as
(
	select 
		customer_key,
		case 
			when DATEDIFF(month,first_order,last_order) >=12 and total_spending>5000 then 'Important'
			when datediff(month,first_order,last_order)<12 and total_spending<5000 then 'Regular'
			else	
				'New Customer'
		end as partition 
	from cte_customer_info
)
select 
	partition,
	count(customer_key) 
from cte_partition_info
group by partition





/* 
=================================================================
Customer Report 
=================================================================
Purpose:
	This report consolidates key customer metrics and behaviors

Highlights:
	1. Gathers essential fields such as names, ages and transaction details.
	2. segments customers into categories (important, Regular, New) and age groups.
	3. Aggregates customer level metrics:
		- total orders
		- total sales
		- total quantity purchased
		- total products
		- lifespan(in months)
	4. Calculates:
		- recency (months since last order) 
		- average order value
		- average monthly spending
==================================================================
*/
with base_query as (
-- Step 1: Retrieving columns
select 
	f.order_number,
	f.product_key,
	f.order_date,
	f.sales_amount,
	f.quantity,
	c.customer_key,
	concat(coalesce(c.first_name,''),' ',coalesce(c.last_name,'')) as full_name,
	c.customer_number,
	datediff(year,c.birthdate,getdate()) as age
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key = f.customer_key
where order_date is not null
),
customer_aggregation as 
(
-- Step 2: aggregating functions
select 
	customer_key,
	customer_number,
	full_name,
	age,
	count(distinct order_number) as total_orders,
	sum(sales_amount) as total_sales,
	sum(quantity) as total_quantity,
	count(distinct product_key) as total_products,
	max(order_date) as last_order,
	datediff(month,min(order_date),max(order_date)) as lifespan
from base_query
group by customer_key,
	customer_number,
	full_name,
	age
)
-- Reporting query
select 
	customer_key,
	customer_number,
	full_name,
	age,
	case 
		when age<20 then 'Under 20'
		when age between 20 and 29 then '20-29'
		when age between 30 and 39  then '30-39'
		when age between 40 and 49  then '40-49'
		else
			'50 and above'
	end as age_group,
	case 
		when age >=12 and total_sales >5000 then 'Important'
		when age <12 and total_sales<5000 then 'Regular'
		else	
			'New Customer'
	end as customer_segment, 
	last_order,
	datediff(month,last_order,getdate()) as recency,
	total_orders,
	total_sales,
	total_quantity,
	total_products,
	lifespan,
	-- compute average order value
	case
		when total_orders = 0 then 0
		else
			total_sales/total_orders  
	end as average_order_value,
	-- average monthly spend
	case 
		when lifespan = 0 then total_sales
		else
			total_sales/lifespan
	end as average_monthly_spending
from customer_aggregation

/*
================================================================
Creating a view
================================================================
*/
create or alter view gold.report_customers as 
with base_query as (
-- Step 1: Retrieving columns
select 
	f.order_number,
	f.product_key,
	f.order_date,
	f.sales_amount,
	f.quantity,
	c.customer_key,
	concat(coalesce(c.first_name,''),' ',coalesce(c.last_name,'')) as full_name,
	c.customer_number,
	datediff(year,c.birthdate,getdate()) as age
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key = f.customer_key
where order_date is not null
),
customer_aggregation as 
(
-- Step 2: aggregating functions
select 
	customer_key,
	customer_number,
	full_name,
	age,
	count(distinct order_number) as total_orders,
	sum(sales_amount) as total_sales,
	sum(quantity) as total_quantity,
	count(distinct product_key) as total_products,
	max(order_date) as last_order,
	datediff(month,min(order_date),max(order_date)) as lifespan
from base_query
group by customer_key,
	customer_number,
	full_name,
	age
)
-- Reporting query
select 
	customer_key,
	customer_number,
	full_name,
	age,
	case 
		when age<20 then 'Under 20'
		when age between 20 and 29 then '20-29'
		when age between 30 and 39  then '30-39'
		when age between 40 and 49  then '40-49'
		else
			'50 and above'
	end as age_group,
	case 
		when age >=12 and total_sales >5000 then 'Important'
		when age <12 and total_sales<5000 then 'Regular'
		else	
			'New Customer'
	end as customer_segment, 
	last_order,
	datediff(month,last_order,getdate()) as recency,
	total_orders,
	total_sales,
	total_quantity,
	total_products,
	lifespan,
	-- compute average order value
	case
		when total_orders = 0 then 0
		else
			total_sales/total_orders  
	end as average_order_value,
	-- average monthly spend
	case 
		when lifespan = 0 then total_sales
		else
			total_sales/lifespan
	end as average_monthly_spending
from customer_aggregation

/*
=============================================================
Executing the view
=============================================================
*/
select * from gold.report_customers




use data_warehouse;
/*
===============================================================
Product Report
===============================================================
Purpose:
	- This report consolidates key product metrics and behaviors.

Highlights:
	1. Gathers essential fields such as product name, category, subcategory and cost.
	2. Segments products by revenue to identify high performers, Mid-Range or Low performers
	3. Aggregates product-level metrics:
		- total orders
		- total sales
		- total quantity sold
		- total customers (unique) 
		- lifespan (months)
	4. Calculates:
		- Recency
		- Average order revenue
		- Average monthly revenue
===============================================================
*/
with base_query as (
-- Base query
select 
	f.order_number,
	f.customer_key,
	f.product_key,
	f.order_date,
	f.shipping_date,
	f.due_date,
	f.sales_amount,
	f.quantity,
	f.price,
	p.product_id,
	p.category_id,
	p.category,
	p.subcategory,
	p.product_name,
	p.maintenance,
	p.cost,
	p.product_line,
	p.start_date
from gold.fact_sales as f
left join gold.dim_products as p
on f.product_key = p.product_key
where order_date is not null
), 
cte_aggregating_query as(
-- Aggregating query
select 
	product_id,
	product_name,
	category,
	subcategory,
	count(distinct order_number) as total_orders,
	sum(sales_amount) as total_sales,
	sum(quantity) as total_quantity,
	count(distinct customer_key) as total_customers,
	min(order_date) as first_day_order,
	max(due_date) as last_day_delivery,
	max(order_date) as last_day_order,
	datediff(month, min(order_date),max(due_date)) as lifespan
from base_query
group by
	product_id,
	product_name,
	category,
	subcategory
)
-- Calculating the final steps for generating the report
select 
	product_id,
	product_name,
	category,
	subcategory,
	total_sales,
	case
		when total_sales <70000 then 'Low Performers'
		when total_sales between 70000 and 170000 then 'Mid Performers'
		else 'Top Performers'
	end as performance_product,
	total_orders,
	total_quantity,
	first_day_order,
	last_day_delivery,
	lifespan,
	-- recency
	datediff(month,last_day_order, getdate()) as recency,
	-- Average order revenue
	case 
		when total_orders = 0 then total_sales
		else 
			total_sales/total_orders
	end as average_revenue,
	-- average monthly revenue
	case 
		when lifespan = 0 then total_sales
		else 
			total_sales/lifespan
	end as average_monthly_revenue
from cte_aggregating_query;

/* 
=================================================================================================
Creating view
=================================================================================================
*/
go
create or alter view gold.product_report as
with base_query as (
-- Base query
select 
	f.order_number,
	f.customer_key,
	f.product_key,
	f.order_date,
	f.shipping_date,
	f.due_date,
	f.sales_amount,
	f.quantity,
	f.price,
	p.product_id,
	p.category_id,
	p.category,
	p.subcategory,
	p.product_name,
	p.maintenance,
	p.cost,
	p.product_line,
	p.start_date
from gold.fact_sales as f
left join gold.dim_products as p
on f.product_key = p.product_key
where order_date is not null
), 
cte_aggregating_query as(
-- Aggregating query
select 
	product_id,
	product_name,
	category,
	subcategory,
	count(distinct order_number) as total_orders,
	sum(sales_amount) as total_sales,
	sum(quantity) as total_quantity,
	count(distinct customer_key) as total_customers,
	min(order_date) as first_day_order,
	max(due_date) as last_day_delivery,
	max(order_date) as last_day_order,
	datediff(month, min(order_date),max(due_date)) as lifespan
from base_query
group by
	product_id,
	product_name,
	category,
	subcategory
)
-- Calculating the final steps for generating the report
select 
	product_id,
	product_name,
	category,
	subcategory,
	total_sales,
	case
		when total_sales <70000 then 'Low Performers'
		when total_sales between 70000 and 170000 then 'Mid Performers'
		else 'Top Performers'
	end as performance_product,
	total_orders,
	total_quantity,
	first_day_order,
	last_day_delivery,
	lifespan,
	-- recency
	datediff(month,last_day_order, getdate()) as recency,
	-- Average order revenue
	case 
		when total_orders = 0 then total_sales
		else 
			total_sales/total_orders
	end as average_revenue,
	-- average monthly revenue
	case 
		when lifespan = 0 then total_sales
		else 
			total_sales/lifespan
	end as average_monthly_revenue
from cte_aggregating_query;
go

/*
===================================================================
Executing the view
===================================================================
*/

select * from gold.product_report