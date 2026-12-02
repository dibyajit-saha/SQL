Use cohort130;

select * from Movies;
select distinct Director from Movies;  #### Distinct means unique
select * from movies order by Length_mins desc limit 2 offset 2;

### Exercise - 4
select distinct Director from Movies order by Director asc;
select title, year from movies order by year desc limit 4;
select title from movies order by title asc limit 5;
select title from movies order by title asc limit 5 offset 5;


Select * from movies;
select * from movie_sales;
-- Exercise  - 6
select m.title, ms.Domestic_sales, ms.International_sales
from movies m inner join movie_sales ms
on m.id = ms.Movie_id;

SELECT 
    title, Domestic_sales, International_sales
FROM
    movies
        INNER JOIN
    movie_sales ON movies.id = movie_sales.Movie_id
WHERE
    Domestic_sales < International_sales;

SELECT 
    title, rating
FROM
    movies
        INNER JOIN
    movie_sales ON movies.id = movie_sales.Movie_id
ORDER BY rating DESC;

select * from building_capacity;
select * from employee;

-- Exercise - 7
select distinct Building from employee;
select * from building_capacity;

SELECT DISTINCT
    building_name, role
FROM
    building_capacity
        LEFT JOIN
    employee ON building_name = building;
    
select * from employee_building;
-- Exercise -  8
Select Name, Role from employee_building where Building is null;

SELECT DISTINCT
    building_name, role
FROM
    building_capacity
        LEFT JOIN
    employee_building ON building_capacity.building_name = employee_building.building
WHERE
    role IS NULL;

-- Exercise - 9
select * from movies;
select * from movie_sales;
select title, (Domestic_sales + International_sales) / 1000000 as Combined_Sales_millions
from movies inner join movie_sales 
on id = movie_id; 

select title, rating*10 as Percentage_Rating
from movies inner join movie_sales 
on id = movie_id; 

select title, year from movies where year % 2 = 0;


















