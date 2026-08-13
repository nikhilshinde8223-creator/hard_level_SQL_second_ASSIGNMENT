##see all databases in our workbench
show databases;
##use that database
use pizza_data_db;
##selecting all tables from database
select* from order_details;
select* from orders;
select* from pizza_types;
select* from pizzas;

##Q1.Retrieve the total number of orders placed. 
##QUERY:-
select count(order_id) as'total orders'from orders;

##Q2.Calculate the total revenue generated from pizza sales.
##QUERY:-
 select round(sum(p.price*od.quantity),2) as 'total revenue'
 from  order_details od
 join pizzas p
 on od.pizza_id=p.pizza_id;
 
 ##Q3.Identify the highest-priced pizza. 
 ##QUERY:-
 select (pt.name) as 'pizza_name',
 pi.price
 from pizzas pi
 join pizza_types pt
 on pi.pizza_type_id=pt.pizza_type_id
 order by pi.price desc 
 limit 5;
 
##Q4.Identify the most common pizza size ordered. 
##QUERY:-
select p.size,
count(*)as total_orders
 from order_details od
join  pizzas p
on od.pizza_id=p.pizza_id
group by p.size
order by total_orders desc
limit 5;

##Q5.List the top 5 most ordered pizza types along with their quantities.
##QUERY:-
select pt.name as pizza_name,
sum(od.quantity) as'total_quantity'
from order_details od
join pizzas p
on od.pizza_id=p.pizza_id
join pizza_types pt
on p.pizza_type_id=pt.pizza_type_id
group by pt.name
order by total_quantity desc
limit 5;
 
##Q6.Join the necessary tables to find the total quantity of each pizza category ordered.
##QUERY:-
select pt.category,
sum(od.quantity) as 'total_quantity'
 from order_details od
join pizzas p
on od.pizza_id=p.pizza_id
join pizza_types pt
on p.pizza_type_id=pt.pizza_type_id
group by pt.category;

##Q7.Determine the distribution of orders by hour of the day.
##QUERY:- 
select hour(ord.time)  as hour,
count(*) as "orders_by_hours"
from orders ord 
group by hour(ord.time);

 ##Q8.Join relevant tables to find the category-wise distribution of pizzas.
 ##QUERY:-
 select pt.category ,count(*) as category_wise_distribution
 from pizza_types pt
 join pizzas pi
 on pt.pizza_type_id=pi.pizza_type_id
 group by pt.category;
 
##Q9.Group the orders by date and calculate the average number of pizzas ordered per day.
##QUERY:-
select round(avg(total_pizzas_per_day),2) as 'avg_pizzas_per_day' 
from (select o.date,
sum(od.quantity)as 'total_pizzas_per_day'
from orders o
join order_details od
on o.order_id=od.order_id
group by o.date) as daily_orders;

##Q10.Determine the top 3 most ordered pizza types based on revenue. 
##QUERY:-
select pt.name, sum(od.quantity*p.price) as Revenue
from order_details od 
join pizzas p
on od.pizza_id=p.pizza_id
join pizza_types pt
on p.pizza_type_id=pt.pizza_type_id
group by pt.name
order by Revenue desc
limit 3;

##Q11.Calculate the percentage contribution of each pizza type to total revenue.
##QUERY:-
SELECT 
    pt.name AS pizza_type,
    SUM(od.quantity * p.price) AS revenue,
    (SUM(od.quantity * p.price) / 
        (SELECT SUM(od2.quantity * p2.price)
         FROM order_details od2
         JOIN pizzas p2
         ON od2.pizza_id = p2.pizza_id)
    ) * 100 AS percentage_contribution
FROM order_details od
JOIN pizzas p
ON od.pizza_id = p.pizza_id
JOIN pizza_types pt
ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY percentage_contribution DESC;

##Q12.Analyze the cumulative revenue generated over time.
##QUERY:-
SELECT
    DATE(o.date) AS order_date,
    round(SUM(od.quantity * p.price),2) AS daily_revenue,
    round(SUM(SUM(od.quantity * p.price))OVER (
        ORDER BY DATE(o.date)
    ),2) AS cumulative_revenue
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
GROUP BY DATE(o.date)
ORDER BY order_date;

##Q13.Determine the top 3 most ordered pizza types based on revenue for each pizza category.
##QUERY:-
SELECT
    category,
    pizza_type,
    revenue
FROM (
    SELECT
        pt.category,
        pt.name AS pizza_type,
        SUM(od.quantity * p.price) AS revenue,
        RANK() OVER (
            PARTITION BY pt.category
            ORDER BY SUM(od.quantity * p.price) DESC
        ) AS ranking
    FROM order_details od
    JOIN pizzas p
        ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt
        ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
) AS ranked_pizzas
WHERE ranking <= 3
ORDER BY category, ranking;

 
 
