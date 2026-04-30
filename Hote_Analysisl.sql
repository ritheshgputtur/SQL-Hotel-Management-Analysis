#create database
CREATE DATABASE HOTEL;
USE HOTEL;

# create tables
CREATE TABLE customers (
	CustomerID INT PRIMARY KEY, 
	CustomerAge INT NOT NULL, 
	CustomerGender VARCHAR(10), 
	CustomerCountry VARCHAR(100)
);

CREATE TABLE rooms (
	RoomNumber INT PRIMARY KEY, 
	Capacity INT, 
	RoomType VARCHAR(20), 
	BasePrice int
);

CREATE TABLE orders (
	OrderID INT PRIMARY KEY, 
	CustomerIDs VARCHAR(100), 
	CustomerCount INT,
    RoomNumber INT,
    CheckInDate DATE,
    CheckOutDate DATE,
    StayDuration INT,
    TotalCost FLOAT,
    PaymentMethod VARCHAR(50),
    SeasonalFactor VARCHAR(50),
    FOREIGN KEY (RoomNumber) REFERENCES rooms(RoomNumber)
);


select * from customers;
select * from rooms;
select * from orders;

# Cleaning of customer table
## Check null
SELECT * FROM customers
WHERE CustomerID IS NULL
OR CustomerAge IS NULL
OR CustomerGender IS NULL
OR CustomerCountry IS NULL;

## Check duplicate
SELECT customerID, count(*) AS IDcount
FROM customers
GROUP BY customerID
HAVING IDcount > 1;

## check age
SELECT * FROM customers
WHERE CustomerAge<0 OR CustomerAge>120;

## Check gender
SELECT DISTINCT CustomerGender FROM customers;

## check county 
SELECT * FROM customers
WHERE CustomerCountry = '';

UPDATE customers
SET CustomerCountry = UPPER(CustomerCountry);

SELECT * FROM customers;

# Cleaning of rooms table
## Check null
SELECT * FROM rooms
WHERE RoomNumber IS NULL
OR Capacity IS NULL
OR RoomType IS NULL
OR BasePrice IS NULL;

## Check duplicate
SELECT RoomNumber, count(*) 
FROM rooms
GROUP BY RoomNumber
HAVING count(*) > 1;

## check room type
SELECT DISTINCT RoomType FROM rooms;

# Cleaning of orders table
## Check null
SELECT * FROM orders
WHERE OrderID IS NULL
OR CustomerIDs IS NULL
OR CustomerCount IS NULL
OR RoomNumber IS NULL
OR CheckInDate IS NULL
OR CheckOutDate IS NULL
OR StayDuration IS NULL
OR TotalCost IS NULL
OR PaymentMethod IS NULL
OR SeasonalFactor IS NULL;

## Check duplicate
SELECT OrderID, count(*) AS IDcount
FROM orders
GROUP BY OrderID
HAVING IDcount > 1;

## check roomnumber
SELECT * FROM orders
WHERE RoomNumber<=100 OR RoomNumber>120;

## check paymentmethod
SELECT DISTINCT PaymentMethod FROM orders;

SELECT * FROM orders
WHERE PaymentMethod = '';

## check seasonal factor
SELECT DISTINCT SeasonalFactor FROM orders;

SELECT * FROM orders
WHERE SeasonalFactor = '';

## create new table order_customer to solve customerIDs col problem in order table
CREATE TABLE order_customers (
	order_IDs INT,
    customer_IDs INT,
    FOREIGN KEY (order_IDs) REFERENCES orders (OrderID),
    FOREIGN KEY (customer_IDs) REFERENCES customers (CustomerID)
);

CREATE TABLE numbers (
    n INT PRIMARY KEY
);

INSERT INTO numbers (n) VALUES 
(1),(2),(3),(4),(5),(6),(7),(8),(9),(10);

SELECT * FROM numbers;

INSERT INTO order_customers (order_IDs, customer_IDs)
SELECT 
    o.OrderID,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(o.CustomerIDs, ',', numbers.n), ',', -1)) AS CustomerID
FROM orders o
JOIN numbers 
ON LENGTH(o.CustomerIDs) - LENGTH(REPLACE(o.CustomerIDs, ',', '')) >= numbers.n - 1;

SELECT * FROM order_customers;

# check value are same  
SELECT 
	OrderID,
    CustomerIDs
FROM orders
WHERE OrderID = 5147;

SELECT * FROM order_customers
WHERE order_IDs = 5147;

# check duplicate customer id within each order 
SELECT order_IDs, customer_IDs, COUNT(*) AS duplicate_count
FROM order_customers
GROUP BY order_IDs, customer_IDs
HAVING COUNT(*) > 1;

# sum of customer count in orders table and row counts of order_customer table should be equal
SELECT SUM(CustomerCount) FROM orders;
-- 7188
select count(*) From order_customers;


#QUESTIONS

## 1. Total number of customers?
SELECT COUNT(CustomerID) AS Total_customers_count
FROM customers;

## 2. Total number of orders?
SELECT COUNT(*) AS Total_orders_count
FROM orders;

## 3. Total Revenue?
SELECT ROUND(SUM(TotalCost), 2)AS Total_Revenue
FROM orders;

## 4. Total revenue group by month 
SELECT MONTHNAME(CheckInDate) AS Month_name, ROUND(SUM(TotalCost), 2) AS Total_revenue
FROM orders
GROUP BY Month_name
ORDER BY Total_revenue DESC;

## Total orders group by month 
SELECT MONTHNAME(CheckInDate) AS Month_name, COUNT(orderID) AS Total_order
FROM orders
GROUP BY Month_name
ORDER BY Total_order DESC;

## 5. Top 5 frequent customers
SELECT customer_IDs, COUNT(order_IDs) As Total_orders
FROM order_customers
GROUP BY customer_IDs
ORDER BY Total_orders DESC
LIMIT 5;

## 6. Total orders group by RoomType in descending order
SELECT r.RoomType, COUNT(o.orderID) AS Total_orders
FROM orders o
JOIN rooms r
ON o.RoomNumber = r.RoomNumber
GROUP BY r.RoomType
ORDER BY Total_orders DESC; 


## 7. Total revenue group by roomtype 
SELECT r.RoomType, ROUND(SUM(o.TotalCost), 2) AS Total_Revenue
FROM orders o
JOIN rooms r
ON r.RoomNumber = o.RoomNumber
GROUP BY r.RoomType
ORDER BY Total_Revenue DESC;

## 8. Most used payment method
SELECT PaymentMethod, COUNT(*) AS order_count
FROM orders
GROUP BY PaymentMethod
ORDER BY order_count DESC
LIMIT 1;

## 9. Top 5 country has most customers
SELECT CustomerCountry, COUNT(*) AS Customer_count
FROM customers
GROUP BY CustomerCountry
ORDER BY Customer_count DESC
LIMIT 5;

## 10. Top 5 country has most orders
SELECT C.CustomerCountry, COUNT(o.Order_IDs) AS Order_count
FROM customers c
JOIN order_customers o
ON c.CustomerID = o.customer_IDs
GROUP BY c.CustomerCountry
ORDER BY Order_count DESC
LIMIT 5;
