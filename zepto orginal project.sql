drop table if exists zepto;

CREATE TABLE zepto (
    sku_id SERIAL PRIMARY KEY,
    category VARCHAR(120),
    name VARCHAR(150) NOT NULL,
    mrp NUMERIC(8,2),
    discountpercent NUMERIC(5,2),
    availableQuantity INTEGER,
    discountedSellingPrice NUMERIC(8,2),
    weightInGms INTEGER,
    outOfStock BOOLEAN,
    quantity INTEGER
);

--DATA EXPLORATION 

--count of rows
SELECT COUNT (*) FROM zepto;

--sample data 
SELECT * FROM zepto 
LIMIT 10;

--Null values 
SELECT *
FROM zepto
WHERE name IS NULL
   OR category IS NULL
   OR mrp IS NULL
   OR discountPercent IS NULL
   OR discountedSellingPrice IS NULL
   OR weightInGms IS NULL
   OR availableQuantity IS NULL
   OR outOfStock IS NULL
   OR quantity IS NULL;

--Different product categories
SELECT DISTINCT category
FROM zepto 
ORDER BY category;

--products in stock and out of stock 
SELECT outOfStock, COUNT (sku_id)
FROM zepto 
GROUP BY outOfStock;

--product name present multiple times
SELECT name, COUNT (sku_id) as "Number of SKUs"
FROM zepto
GROUP BY name
HAVING count (sku_id) > 1
ORDER BY count (sku_id) DESC;

--data cleaning 

--products with price = 0 
SELECT * FROM zepto 
WHERE mrp = 0 OR discountedSellingPrice = 0;

DELETE FROM zepto 
WHERE mrp = 0;

--convert paisa to rupees 
UPDATE zepto
SET mrp = mrp/100.0,
discountedSellingPrice = discountedSellingPrice/100.0;

SELECT mrp, discountedSellingPrice FROM zepto


1--Find the top 10 best-value products based on the discount percentage.
SELECT name, category, mrp, discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;

2--What are the products with high MRP but out of stock?
SELECT DISTINCT name, mrp
FROM zepto
WHERE OutOfStock = TRUE and mrp > 300
ORDER BY mrp DESC;

3--Calculate the estimated revenue for each category.
SELECT category,
SUM(discountedSellingPrice * availableQuantity) AS total_revenue
FROM zepto
GROUP BY category
ORDER BY total_revenue;

4--Find all products where MRP is greater than ₹500 and discount is less than 10%.
SELECT DISTINCT name, mrp, discountPercent
FROM zepto 
WHERE mrp > 500 AND discountPercent < 10
ORDER BY mrp DESC, discountPercent DESC;

5--Identify the top 5 categories offering the highest average discount percentage.
SELECT category,
ROUND(AVG(discountPercent),2) AS avg_discount
FROM zepto
GROUP BY category 
ORDER BY avg_discount DESC 
LIMIT 5;

6--ind the price per gram for products above 100g and sort by best value.
SELECT DISTINCT name, weightInGms, discountedSellingPrice,
ROUND(discountedSellingPrice / weightInGms, 2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram;

7--Group the products into categories like Low, Medium, and Bulk based on weight.
SELECT DISTINCT name, weightInGms,
CASE
WHEN weightInGms < 1000 THEN 'Low'
WHEN weightInGms < 5000 THEN 'Medium'
ELSE 'Bulk'
END AS weight_category
FROM zepto
LIMIT 20;


8--What is the total inventory weight per category?
SELECT category,
SUM(weightInGms * availableQuantity) AS total_weight
FROM zepto
GROUP BY category
ORDER BY total_weight;

--9 Find total available quantity of products in each category and show only categories with quantity greater than 50
WITH category_quantity AS (
SELECT category, SUM(availableQuantity) AS total_quantity
FROM zepto
GROUP BY category
)
SELECT * FROM category_quantity
WHERE total_quantity > 50;

--10 Window Function – Rank products within each category based on discounted selling price
SELECT category,name
discountedSellingPrice,
RANK() OVER (PARTITION BY category ORDER BY discountedSellingPrice DESC) AS price_rank
FROM zepto
LIMIT 25;

