CREATE DATABASE ikea_analysis;
USE ikea_analysis;

CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(100),gender VARCHAR(20),age INT,
  city VARCHAR(50),state VARCHAR(50),membership_type VARCHAR(50),preferred_room VARCHAR(50));
describe customers

CREATE TABLE products (product_id INT PRIMARY KEY,product_name VARCHAR(150),category VARCHAR(50),material VARCHAR(50),
  price DECIMAL(12,2),stock_quantity INT,assembly_required VARCHAR(10));
describe products

CREATE TABLE stores (store_id INT PRIMARY KEY, store_name VARCHAR(150), city VARCHAR(50),
  state VARCHAR(50), region VARCHAR(50), store_type VARCHAR(50), floor_area_sqft INT);
describe stores

CREATE TABLE sales (sale_id INT PRIMARY KEY, customer_id INT, product_id INT, store_id INT, quantity INT, 
sales_amount DECIMAL(12,2), payment_method VARCHAR(50), sales_channel VARCHAR(50), sale_date VARCHAR(20),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
FOREIGN KEY (product_id) REFERENCES products(product_id),
FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

describe sales

select * from customers;
select * from stores;
select * from products;
select * from sales;

ALTER TABLE sales ADD COLUMN sales_date DATE;
SET SQL_SAFE_UPDATES=0;

UPDATE sales
SET sales_date = STR_TO_DATE(sale_date, '%d-%m-%Y');

ALTER TABLE sales DROP COLUMN sale_date;

describe sales
select * from sales

##BUSINESS QUESTIONS

1--Count total customers.
SELECT COUNT(*) AS total_customers FROM customers;

2--Count total products.
SELECT COUNT(*) AS total_products FROM products;

3--Count total stores.
SELECT COUNT(*) AS total_stores FROM stores;

4--Count total sales transactions.
SELECT COUNT(*) AS total_sales FROM sales;

5--Find total revenue.
SELECT SUM(sales_amount) AS total_revenue FROM sales;

6--Find average sales amount.
SELECT AVG(sales_amount) AS avg_sales_amount FROM sales;

7--Revenue by payment method.
SELECT payment_method, SUM(sales_amount) AS revenue
FROM sales
GROUP BY payment_method;

8--Revenue by sales channel.
SELECT sales_channel, SUM(sales_amount) AS revenue
FROM sales
GROUP BY sales_channel;

9--Total quantity sold.
SELECT SUM(quantity) AS total_quantity_sold FROM sales;

10--Top 5 highest sales transactions.
SELECT * FROM sales
ORDER BY sales_amount DESC
LIMIT 5;

11--Lowest 5 sales transactions.
SELECT * FROM sales
ORDER BY sales_amount ASC
LIMIT 5;

12--Revenue by product category.
SELECT p.category, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;

13--Revenue by store.
SELECT st.store_name, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN stores st ON s.store_id = st.store_id
GROUP BY st.store_name
ORDER BY revenue DESC;

14--Revenue by city.
SELECT st.city, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN stores st ON s.store_id = st.store_id
GROUP BY st.city
ORDER BY revenue DESC;

15--Revenue by region.
SELECT st.region, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN stores st ON s.store_id = st.store_id
GROUP BY st.region
ORDER BY revenue DESC;

16--Number of customers by membership type.
SELECT membership_type, COUNT(*) AS customer_count
FROM customers
GROUP BY membership_type;

17--Revenue by gender.
SELECT c.gender, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.gender;

18--Revenue by membership type.
SELECT c.membership_type, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.membership_type
ORDER BY revenue DESC;

19--. Top 10 customers by revenue.
SELECT c.customer_id, c.customer_name, SUM(s.sales_amount) AS total_spent
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC
LIMIT 10;

20--Revenue by preferred room.
SELECT c.preferred_room, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.preferred_room
ORDER BY revenue DESC;

21--Customer count by state.
SELECT state, COUNT(*) AS customer_count
FROM customers
GROUP BY state
ORDER BY customer_count DESC;

22--Top 10 products by revenue.
SELECT p.product_name, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 10;

23--Products with low stock.
SELECT product_id, product_name, stock_quantity
FROM products
WHERE stock_quantity < 20
ORDER BY stock_quantity ASC;

24--Average product price by category.
SELECT category, AVG(price) AS avg_price
FROM products
GROUP BY category;

25--Assembly required vs non-assembly revenue.
SELECT p.assembly_required, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.assembly_required;

26--Category-wise quantity sold.
SELECT p.category, SUM(s.quantity) AS total_quantity
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY total_quantity DESC;

27--Store-wise total orders.
SELECT st.store_name, COUNT(s.sale_id) AS total_orders
FROM sales s
JOIN stores st ON s.store_id = st.store_id
GROUP BY st.store_name
ORDER BY total_orders DESC;

28--Revenue by store type.
SELECT st.store_type, SUM(s.sales_amount) AS revenue
FROM sales s
JOIN stores st ON s.store_id = st.store_id
GROUP BY st.store_type;

29--Monthly revenue trend.
SELECT DATE_FORMAT(sales_date, '%Y-%m') AS month,
  SUM(sales_amount) AS revenue
FROM sales
GROUP BY month
ORDER BY month;

30--Monthly orders trend.
SELECT 
  DATE_FORMAT(sales_date, '%Y-%m') AS month,
  COUNT(sale_id) AS total_orders
FROM sales
GROUP BY month
ORDER BY month;

31--Rank products by revenue.
SELECT p.product_name,
  SUM(s.sales_amount) AS revenue,
  RANK() OVER (ORDER BY SUM(s.sales_amount) DESC) AS revenue_rank
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_name;

32--Rank stores within each region by revenue.
SELECT region, store_name, revenue,
  RANK() OVER (PARTITION BY region ORDER BY revenue DESC) AS store_rank
FROM (SELECT st.region, st.store_name, SUM(s.sales_amount) AS revenue
  FROM sales s
  JOIN stores st ON s.store_id = st.store_id
  GROUP BY st.region, st.store_name
) x;

33--Find running total revenue by date.
SELECT sales_date,
  SUM(sales_amount) AS daily_revenue,
  SUM(SUM(sales_amount)) OVER (ORDER BY sales_date) AS running_total
FROM sales
GROUP BY sales_date
ORDER BY sales_date;

34--Find customers whose total purchase amount is greater than ₹50,000
SELECT c.customer_id, c.customer_name,
    SUM(s.sales_amount) AS total_spent
FROM customers c JOIN sales s
ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(s.sales_amount) > 50000;

35--Find stores generating revenue above ₹1,00,000
SELECT st.store_id, st.store_name,
    SUM(s.sales_amount) AS total_revenue
FROM stores st
JOIN sales s
ON st.store_id = s.store_id
GROUP BY st.store_id, st.store_name
HAVING SUM(s.sales_amount) > 100000;

36--Which categories have an average product price greater than ₹20,000?
SELECT category, AVG(price) AS avg_price
FROM products
GROUP BY category
HAVING AVG(price) > 20000;

37--Find materials having more than 10 products
SELECT material,
    COUNT(*) AS total_products
FROM products
GROUP BY material
HAVING COUNT(*) > 10;

38--Find month-over-month revenue growth.
SELECT month, revenue,
  LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue,
  revenue - LAG(revenue) OVER (ORDER BY month) AS revenue_growth
FROM (
  SELECT 
    DATE_FORMAT(sales_date, '%Y-%m') AS month,
    SUM(sales_amount) AS revenue
  FROM sales
  GROUP BY month
) x;

39--Find stores selling more than 200 products
SELECT st.store_name,
    SUM(s.quantity) AS total_units
FROM stores st
JOIN sales s
ON st.store_id = s.store_id
GROUP BY st.store_name
HAVING SUM(s.quantity) > 2;




























