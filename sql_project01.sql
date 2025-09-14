--Mini project

--1.Toatl sales amount by region
select * from sales;
select * from customer;

select c.region,
	   round(sum(s.sales)) as total_sales
	   from customer as c
	   join sales as s
	   on c.customer_id=s.customer_id
	   group by c.region;

--2. top selling product
select * from product;
select * from sales;

select product_name,total_sales,
dense_rank() over (order by total_sales desc)
from
	(select
       p.product_name,
	   round(sum(s.sales)) as total_sales
	   from product as p
	   join sales as s
	   on p.product_id=s.product_id
	   group by 1)
	   as sales_order
	   limit 5;

--3. discunt impact on profit

select discount,
	   round (avg(profit)::numeric,2) as Average_Profit,
	   round(sum(profit) :: numeric,2) as total_profit
from sales
group by discount
order by discount;
	
---4.sales by customer segment
select * FROM customer;
select * from sales;
select 
	c.segment,
	round(sum(s.sales))as total_sales
from
	customer as c
	join sales as s
	on c.customer_id=s.customer_id
group by c.segment;

--5.product category sales
--total sales for each product category
select * from sales;
select * from product;

select 
	p.category,
	round(sum(s.sales))as total_sales
from product as p
join sales as s
	on p.product_id=s.product_id
group by p.category;

--6.Customer order by ship mode
--how many orders are shipped in each shipping mode
select 
	ship_mode,
	count(order_id)as total_orders
from sales
group by 1;

--7.sales by Date
--total sales for each month

select * from sales;

select
	TO_CHAR(order_date, 'Month') AS month_name,
	round(sum(sales)) as total_sales
from sales
Group by TO_CHAR(order_date, 'Month')
order by min(order_date);

--8.customer distribution by state
--how many customers are there in each state

select * from sales;
select * from customer;

select
	 state,
	 count(customer_id)as total_customer
from customer
group by state
order by count(customer_id) ;

--9.top 5 customer by sales
select * from customer;
select 
	c.customer_name,
	round(sum(s.sales))as total_sales
from customer as c
join sales as s
	on c.customer_id=s.customer_id
group by c.customer_name
order by total_sales desc
limit 5;

--10. what is the total sales for each subcategory
select * from sales;
select * from product;

select
	p.sub_category,
	round(sum (s.sales))as total_sales
from product as p
join sales as s
	on p.product_id=s.product_id
group by p.sub_category
order by total_sales desc;

--11.Rank product by sales
--rank products by their total sales within each product categroy
select
	product_name,
	category,
	total_sales,
	dense_rank() over ( partition by category order by total_sales)
from 
		(select
			p.product_name,
			p.category,
			(sum (s.sales)) as total_sales
		from product as p
		join sales as s
		on p.product_id=s.product_id
		group by p.product_name,p.category)
		limit 10;

--12.cumulative sales by date
-- cumulative sales over time(running total) for each product

select 
	product_id,
	order_date,
	round(sum(sales) over (order by order_date)::numeric,2) as running_total
from sales
limit 10;

--13. find top 3 customers by profit within each region

select * from sales;
select * from customer;


select 
	customer_name,
	region,
	total_profit,
	dense_rank() over (partition by region order by total_profit desc)
from
	(select 
		c.region,
		c.customer_name,
		round(sum(s.profit)) as total_profit
		from customer as c
		join sales as s
		on c.customer_id=s.customer_id
		group by region,c.customer_name)
limit 3;

--14.Average sales by segment with row number
--Find average sales of each segemnt 
--and assign a row number to each customer based on their sales

select * from sales;
select * from customer;

select
	c.customer_name,
	c.customer_id,
	c.segment,
	s.sales,
	round(avg(s.sales) over( partition by c.segment)::numeric,2) as average_sales,
	row_number() over (partition by c.segment order by s.sales desc) as row_number
from customer as c
join sales as s
	on c.customer_id=s.customer_id
group by 1,2,3,4
limit 10;


--15. difference in sales between consecutive days for each product
SELECT  
    p.product_id,
    p.product_name
    s.order_date,
    s.sales,
    LAG(s.sales, 1, 0) OVER (
        PARTITION BY p.product_name 
        ORDER BY s.order_date
    ) AS prev_day_sales,
    s.sales - LAG(s.sales, 1, 0) OVER (
        PARTITION BY p.product_name 
        ORDER BY s.order_date
    ) AS sales_diff
FROM sales AS s
JOIN product AS p
    ON s.product_id = p.product_id
ORDER BY p.product_name, s.order_date;

--16. find percent of total sales by region
-- how can we calculate the percentage of total sales contributed by each region

	
select * from sales;
select * from customer;

select 
	c.region,
	round(sum(s.sales)::numeric,2) as region_sales,
	round((sum(s.sales) * 100
		 /sum(sum(s.sales)) over()):: numeric,2)
	as percent_of_total
from customer as c
join sales as s
	on c.customer_id=s.customer_id
group by c.region
order by percent_of_total desc;

--17.Calculate moving average of Sales
--calculate moving average of sales over last 3 orders for each product

SELECT 
    p.product_id,
    p.product_name,
    s.order_date,
    s.sales,
    AVG(s.sales) OVER (
        PARTITION BY p.product_id
        ORDER BY s.order_date
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_3_orders
FROM sales AS s
JOIN product AS p
    ON s.product_id = p.product_id
ORDER BY p.product_id, s.order_date;

--18.Find the largest and smallest order by customer

select 
	c.customer_id,
	c.customer_name,
	min(s.sales) as minimum_order,
	max(s.sales) as maximum_order
from customer as c
join sales as s
	on c.customer_id=s.customer_id
	group by 1,2;

--19.Running Total of Profit by Customer
--calculate the running total of profit for each customer

select 
	c.customer_id,
	c.customer_name,
	s.order_date,
	s.profit,
	sum(s.profit) over ( partition by customer_name order by s.order_date) as running_total
from customer as c
join sales as s
	on c.customer_id=s.customer_id
group by 1,2,3,4;
		
--20.Calculate Dense Rank of Sales by Ship Mode
--assign a dense rank to each sale based on total sales, grouped
--by ship mode?

select * from sales;

select 
	round(sum(sales))as total_sales,
	ship_mode,
	dense_rank() over (order by sum(sales) desc)
	from sales
group by ship_mode ;


