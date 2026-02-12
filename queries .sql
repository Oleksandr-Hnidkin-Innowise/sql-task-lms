-- 1 Output the number of movies in each category, sorted descending.
SELECT COUNT(film_category.film_id), category.name
from category JOIN film_category
ON category.category_id = film_category.category_id
GROUP BY category.name
ORDER BY count DESC

-- 2 Output the 10 actors whose movies rented the most, sorted in descending order.
SELECT 
    a.first_name, 
    a.last_name, 
    COUNT(r.rental_id) AS rental_count
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN inventory i ON fa.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY rental_count DESC
LIMIT 10;

-- 3 Output the category of movies on which the most money was spent.
SELECT * from sales_by_film_category
order by total_sales DESC
LIMIT 1

-- 4 Print the names of movies that are not in the inventory. Write a query without using the IN operator.

SELECT film_id FROM film EXCEPT SELECT film_id FROM inventory
--or
SELECT f.title 
from film as f
left join inventory as i
on f.film_id = i.film_id
WHERE i.film_id IS NULL

-- 5 Output the top 3 actors who have appeared the most in movies in the “Children” category. If several actors have the same number of movies, output all of them.
select concat(a.first_name, ' ', a.last_name) as full_name,
COUNT(f.film_id)
from actor as a
join film_actor as fa
on a.actor_id = fa.actor_id
join film as f 
on fa.film_id = f.film_id
join film_category as fc
on f.film_id = fc.film_id
join category as c 
on fc.category_id = c.category_id 
WHERE c.name = 'Children'
GROUP BY a.actor_id
ORDER BY count DESC
limit 3

-- 6 Output cities with the number of active and inactive customers (active - customer.active = 1). Sort by the number of inactive customers in descending order.
SELECT 
    ci.city,
    SUM(CASE WHEN cu.active = 1 THEN 1 ELSE 0 END) AS active_customers,
    SUM(CASE WHEN cu.active = 0 THEN 1 ELSE 0 END) AS inactive_customers
FROM customer as cu
JOIN address as a ON cu.address_id = a.address_id
JOIN city as ci ON a.city_id = ci.city_id
GROUP BY ci.city
ORDER BY inactive_customers DESC;

-- 7 Output the category of movies that have the highest number of total rental hours in the city (customer.address_id in this city) and that start with the letter “a”. Do the same for cities that have a “-” in them. Write everything in one query.
select distinct on (cl.city)
cl.city, fl.category,
round (sum (extract (epoch from (r.return_date - r.rental_date)) / 3600)::numeric, 2) as total_hours
from rental as r
join inventory as i 
on r.inventory_id = i.inventory_id
join film_list as fl
on i.film_id = fl.fid
join customer_list as cl
on r.customer_id = cl.id
where (city ILIKE 'a%' or city LIKE '%-%') and r.return_date IS NOT NULL
group by cl.city, fl.category
order by cl.city, total_hours DESC
limit 1