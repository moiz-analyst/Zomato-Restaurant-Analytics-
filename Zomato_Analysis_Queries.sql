create database zomato_sales;
use zomato_sales;
drop table sales;

create table sales(
RestaurantID int,
RestaurantName varchar (255),
CountryCode int,
City varchar(100),
Address varchar(255),
Locality varchar(255),
LocalityVerbose varchar(255),
Longitude decimal(10,8),
Latitude decimal(10,8),
Cuisines varchar(150),
Currency varchar(100),
Has_Table_booking varchar(50),
Has_Online_delivery varchar(50),
Is_delivering_now varchar (50),
Switch_to_order_menu varchar(50),
Price_range int,
Votes int,
Average_Cost_for_two int,
Rating decimal(3,2),
Year_Opening year,
Month_Opening tinyint,
Day_Opening tinyint,
Average_cost_for_two_USD decimal(6,2) 
);

SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE 'C:/Users/tanay/Desktop/zomato dataset/Zomato_Sales.csv'
INTO TABLE sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SET GLOBAL local_infile = 1;
ALTER TABLE sales
MODIFY Longitude DOUBLE,
MODIFY Latitude DOUBLE;

ALTER TABLE sales
MODIFY Average_cost_for_two_USD DECIMAL(10,3);
describe sales;
TRUNCATE TABLE sales;

show warnings;

create table country(
Country_code int,
CountryName varchar(50)
);
drop table country;
select * from country;

LOAD DATA LOCAL INFILE 'C:\\Users\\tanay\\Desktop\\zomato dataset\\Zomata - country.csv'
INTO TABLE country
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

create table calender(
DateKey int,
calender_date date,
calender_year int,
month_no int,
Calender_quarter varchar(20),
month_name varchar(20),
month_year varchar(20),
weekday_no int,
weekday_name varchar(20),
financial_month varchar (20),
financial_quarter varchar(20)
);

drop table calender;


LOAD DATA LOCAL INFILE 'C:\\Users\\tanay\\Desktop\\zomato dataset\\Zomata - Calender.csv'
INTO TABLE calender
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


create table currency(
currency varchar(100),
USD_rate decimal(7,6)
);

drop table currency;
LOAD DATA LOCAL INFILE 'C:\\Users\\tanay\\Desktop\\zomato dataset\\Zomata - currency.csv'
INTO TABLE currency
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

show tables;
select * from sales;
select * from country;
select * from calender;
select * from Currency;

-- Find the Numbers of Resturants based on City and Country. --

select c.CountryName, s.City, count(s.Restaurantname) as no_of_Restaurants from sales s 
join country c on s.CountryCode = c.Country_Code group by c.CountryName, s.City 
order by c.CountryName, no_of_Restaurants desc;

-- 5.Numbers of Resturants opening based on Year , Quarter , Month --

select  c.calender_year, c.Calender_quarter, c.month_name, count(s.RestaurantName) as no_of_Restaurant
from sales s join calender c on s.Year_Opening = c.calender_year group by c.calender_year, c.Calender_quarter, c.month_name
order by c.calender_year,c.Calender_quarter, c.month_name ;

-- 6. Count of Resturants based on Average Ratings --

SELECT
    CASE
        WHEN Rating = 0 THEN 'Not Rated'
        WHEN Rating > 0 AND Rating < 2 THEN '0 - 2'
        WHEN Rating >= 2 AND Rating < 3 THEN '2 - 3'
        WHEN Rating >= 3 AND Rating < 4 THEN '3 - 4'
        WHEN Rating >= 4 AND Rating <= 5 THEN '4 - 5'
    END AS Rating_Bucket,
    COUNT(*) AS No_of_Restaurants
FROM sales
GROUP BY Rating_Bucket
ORDER BY
    CASE
        WHEN Rating_Bucket = 'Not Rated' THEN 1
        WHEN Rating_Bucket = '0 - 2' THEN 2
        WHEN Rating_Bucket = '2 - 3' THEN 3
        WHEN Rating_Bucket = '3 - 4' THEN 4
        WHEN Rating_Bucket = '4 - 5' THEN 5
    END;


-- Create buckets based on Average Price of reasonable size and find out how many resturants falls in each buckets--

select* from sales;

select
case
 when Average_cost_for_two_USD >= 0 and Average_cost_for_two_USD < 100 then "0 - 99"
 when Average_cost_for_two_USD >=100 and Average_cost_for_two_USD < 200 then "100 - 199"
 when Average_cost_for_two_USD >= 200 and Average_cost_for_two_USD < 300 then "200 - 299"
 when Average_cost_for_two_USD >=300 and Average_cost_for_two_USD <400 then "300 - 399"
 when Average_cost_for_two_USD >=400 and Average_cost_for_two_USD <=500 then "400 - 500"
end as price_bucket, count(Restaurantname) as no_of_Restaurant
from sales group by price_bucket order by
case
 when price_bucket = "0 - 99" then 1
 when price_bucket = "100 - 199" then 2
 when price_bucket = "200 - 299" then 3
 when price_bucket = "300 - 399" then 4
 when price_bucket = "400 - 500" then 5
end;

-- 8.Percentage of Resturants based on "Has_Table_booking" --

select * from sales;

select Has_Table_booking, count(RestaurantName) as no_of_restaurant, 
concat(
 round(
 count(RestaurantName)* 100/ (select count(RestaurantName)from sales),2), "%") as percentage
 from sales group by  Has_Table_booking;
 
 -- 9.Percentage of Resturants based on "Has_Online_delivery" --
 
 select * from sales;

select Has_Online_delivery, count(RestaurantName) as no_of_restaurant, 
concat(
 round(
 count(RestaurantName)* 100/ (select count(RestaurantName)from sales),2), "%") as percentage
 from sales group by  Has_Online_delivery;
 
 select * from sales;
 
 -- No of restaurants based on cuisines --
 
 select Cuisines , count(RestaurantName) as no_of_restaurants from sales group by Cuisines order by no_of_restaurants desc;
 
 -- no of Restaurants based on country --
 
 SELECT
    c.CountryName,
    COUNT(s.RestaurantName) AS No_of_Restaurants
FROM sales s
JOIN country c
    ON s.CountryCode = c.Country_code
GROUP BY c.CountryName
ORDER BY No_of_Restaurants DESC;