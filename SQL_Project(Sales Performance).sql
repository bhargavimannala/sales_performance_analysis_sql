/* =========================================================
   PROJECT: SALES PERFORMANCE USING SQL
   DESCRIPTION:
   - Designed Star Schema Database
   - Generated KPIs: Revenue, Top Products,
     Customer Ranking, Regional Trends
========================================================= */

-- =========================================================
-- 1️⃣ DROP TABLES (Optional – For Re-run)
-- =========================================================

DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_region;

-- =========================================================
-- 2️⃣ CREATE DIMENSION TABLES
-- =========================================================

CREATE TABLE dim_date (
    date_id INT PRIMARY KEY,
    full_date DATE,
    year INT,
    quarter INT,
    month INT,
    month_name VARCHAR(20)
);

CREATE TABLE dim_product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE dim_customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE dim_region (
    region_id INT PRIMARY KEY,
    region_name VARCHAR(50)
);

-- =========================================================
-- 3️⃣ CREATE FACT TABLE
-- =========================================================

CREATE TABLE fact_sales (
    sales_id INT PRIMARY KEY,
    date_id INT,
    product_id INT,
    customer_id INT,
    region_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(12,2),

    FOREIGN KEY (date_id) REFERENCES dim_date(date_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id),
    FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
    FOREIGN KEY (region_id) REFERENCES dim_region(region_id)
);

-- =========================================================
-- 4️⃣ INSERT SAMPLE DATA
-- =========================================================

INSERT INTO dim_date VALUES
(1,'2025-01-05',2025,1,1,'January'),
(2,'2025-02-10',2025,1,2,'February'),
(3,'2025-03-15',2025,1,3,'March'),
(4,'2025-04-20',2025,2,4,'April');

INSERT INTO dim_product VALUES
(101,'Laptop','Electronics',50000),
(102,'Mobile','Electronics',20000),
(103,'Tablet','Electronics',30000),
(104,'Headphones','Accessories',3000);

INSERT INTO dim_customer VALUES
(201,'Ravi','Bangalore'),
(202,'Anita','Hyderabad'),
(203,'Rahul','Mumbai'),
(204,'Sneha','Chennai');

INSERT INTO dim_region VALUES
(1,'South'),
(2,'West');

INSERT INTO fact_sales VALUES
(1,1,101,201,1,2,50000,100000),
(2,2,102,202,1,3,20000,60000),
(3,3,103,203,2,1,30000,30000),
(4,4,104,204,1,5,3000,15000),
(5,2,101,202,1,1,50000,50000),
(6,3,102,203,2,2,20000,40000),
(7,4,103,204,1,1,30000,30000);

-- =========================================================
-- 5️⃣ KPI QUERIES
-- =========================================================

-- 🔹 1. TOTAL REVENUE
SELECT SUM(total_amount) AS total_revenue
FROM fact_sales;

-- 🔹 2. TOTAL QUANTITY SOLD
SELECT SUM(quantity) AS total_quantity
FROM fact_sales;

-- 🔹 3. AVERAGE ORDER VALUE
SELECT AVG(total_amount) AS avg_order_value
FROM fact_sales;

-- 🔹 4. REVENUE BY PRODUCT
SELECT p.product_name,
       SUM(f.total_amount) AS revenue
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- 🔹 5. TOP 3 PRODUCTS
SELECT p.product_name,
       SUM(f.total_amount) AS revenue
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 3;

-- 🔹 6. CUSTOMER RANKING (Window Function)

SELECT 
    c.customer_name,
    SUM(f.total_amount) AS total_spent,
    RANK() OVER (ORDER BY SUM(f.total_amount) DESC) AS customer_rank
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.customer_name;

-- 🔹 7. REVENUE BY REGION

SELECT r.region_name,
       SUM(f.total_amount) AS revenue
FROM fact_sales f
JOIN dim_region r ON f.region_id = r.region_id
GROUP BY r.region_name
ORDER BY revenue DESC;

-- 🔹 8. MONTHLY SALES TREND

SELECT d.year,
       d.month,
       d.month_name,
       SUM(f.total_amount) AS monthly_revenue
FROM fact_sales f
JOIN dim_date d ON f.date_id = d.date_id
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

-- 🔹 9. SALES BY CATEGORY

SELECT p.category,
       SUM(f.total_amount) AS revenue
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category;

-- 🔹 10. TOP CUSTOMER IN EACH REGION

SELECT *
FROM (
    SELECT 
        r.region_name,
        c.customer_name,
        SUM(f.total_amount) AS revenue,
        RANK() OVER (PARTITION BY r.region_name 
                     ORDER BY SUM(f.total_amount) DESC) AS region_rank
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_id = c.customer_id
    JOIN dim_region r ON f.region_id = r.region_id
    GROUP BY r.region_name, c.customer_name
) ranked_data
WHERE region_rank = 1;

-- =========================================================
-- 6️⃣ CREATE ANALYTICAL VIEW (FOR BI TOOLS)
-- =========================================================

CREATE VIEW vw_sales_performance AS
SELECT 
    d.year,
    d.quarter,
    d.month_name,
    p.product_name,
    p.category,
    c.customer_name,
    c.city,
    r.region_name,
    f.quantity,
    f.total_amount
FROM fact_sales f
JOIN dim_date d ON f.date_id = d.date_id
JOIN dim_product p ON f.product_id = p.product_id
JOIN dim_customer c ON f.customer_id = c.customer_id
JOIN dim_region r ON f.region_id = r.region_id;