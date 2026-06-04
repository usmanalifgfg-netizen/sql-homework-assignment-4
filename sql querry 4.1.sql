-- ================================================================================
-- HOMEWORK: CLASS 4 - MODIFYING DATA, DDL, DATA TYPES & CONSTRAINTS
-- Database: BikeStores Sample Database
-- Instructions: Write SQL statements to solve each problem below.
-- Answers will be provided in a separate file.
-- ================================================================================

-- ================================================================================
-- SECTION A: DATA TYPES & CONSTRAINTS (Conceptual Questions)
-- ================================================================================

-- Q1: What data type would you use for a product's weight (e.g., 2.5 kg)?

weight decimal(5,3)  12345.999


-- Q2: In the sales.stores table, the zip_code is VARCHAR(5). Why not use INT?

  --Because zip code is a textual identifier not a numeric value using varchar is preffered

 --Because it will preserve leading zeros and no mathematical operation is required on zip codes.

-- Q3: Look at sales.orders.order_status. The comment says 1=Pending,2=Processing,3=Rejected,4=Completed.
--     Is TINYINT a good choice? Why not use INT?

select * from [sales].[orders]
--yes, tinyint is a good choice because it takes only one byte, where as INT takes 4 bytes, which saves alot of storage space.


-- Q4: If you add a CHECK constraint that rating must be BETWEEN 1 AND 5, what happens if you try to INSERT rating = 0?

--IF we try to insert a value = 6 sql sever will throw constraint violation error and the insert operation will fail 
--beacuse the check constraint strictily ensures that only values between 1 and 5 are accepted, thereby preventing any invalid data.

-- Q5: Why does sales.staffs have UNIQUE constraint on email but not on phone?
---email has a unique constraint because email serves as a primary point of communication .
--no two staff can share te exact same official email id


-- ================================================================================
-- SECTION B: DDL (CREATE, ALTER, DROP)
-- ================================================================================

-- Q6: Create a new table called sales.loyalty_programs with the following columns:
--     - program_id (INT, auto-increment starting 1, PRIMARY KEY)
--     - program_name (VARCHAR(100), NOT NULL, UNIQUE)
--     - discount_rate (DECIMAL(3,2), NOT NULL, DEFAULT 0.05, CHECK between 0.00 and 0.50)
--     - start_date (DATE, NOT NULL, DEFAULT GETDATE())
--     - end_date (DATE, NULL)

CREATE TABLE sales.loyalty_programs (
    program_id INT IDENTITY(1,1) NOT NULL,
    program_name VARCHAR(100) NOT NULL UNIQUE,
    
    discount_rate DECIMAL(3,2) NOT NULL
        DEFAULT 0.05
        CHECK (discount_rate BETWEEN 0.00 AND 0.50),

    start_date DATE NOT NULL DEFAULT GETDATE(),
    end_date DATE NOT NULL DEFAULT GETDATE()
);


-- Q7: Add a new column 'loyalty_program_id' (INT, NULL) to the sales.customers table.

    alter table sales.customers
    add [loyalty_program_id] INT null;



-- Q8: Add a FOREIGN KEY constraint to sales.customers.loyalty_program_id that references 
--     sales.loyalty_programs.program_id.

       ALTER TABLE sales.loyalty_programs
       ADD PRIMARY KEY(program_id)
       
       ALTER TABLE sales.customers
       ADD FOREIGN KEY (loyalty_program_id)
       REFERENCES sales.loyalty_programs (program_id);



-- Q9: Change the data type of sales.customers.zip_code from VARCHAR(5) to VARCHAR(10).

    ALTER TABLE sales.customers
    ALTER COLUMN zip_code VARCHAR(10);

-- Q10: Drop the column 'birth_date' from sales.customers (first add it if it doesn't exist, then drop it).

   alter table sales.customers
   add birth_date date null;


   alter table sales.customers
   drop column  birth_date

-- Q11: Create a new table production.product_reviews with appropriate columns and constraints:
--      - review_id (PK, auto-increment)
--      - product_id (FK to production.products)
--      - customer_id (FK to sales.customers)
--      - rating (TINYINT, 1-5)
--      - review_text (VARCHAR(1000))
--      - review_date (DATE, default today)

CREATE TABLE production.product_review (
   review_id  INT IDENTITY (1,1) not null PRIMARY KEY,
   product_id INT not null FOREIGN KEY (product_id) REFERENCES production.products(product_id),
   customer_id INT not null FOREIGN KEY (customer_id) REFERENCES sales.customers(customer_id),
   rating TINYINT not null CHECK (rating between 1 and 5),
   review_text VARCHAR(1000) not null,
   review_date DATE not null DEFAULT GETDATE()
   )


-- ================================================================================
-- SECTION C: INSERT STATEMENTS
-- ================================================================================

-- Q12: Insert a new brand called 'Santa Cruz' into production.brands.

SET IDENTITY_INSERT production.brands on;
        
        INSERT INTO production.brands
        (BRAND_ID, BRAND_NAME)
        VALUES (10, 'Santa cruz')

        SELECT * FROM production.brands;
-- Q13: Insert three new categories at once: 'Mountain', 'Road', 'Hybrid'.
 SELECT * FROM production.categories;
 INSERT INTO production.categories
 (category_name)
 VALUES ('Mountain'), ('Road'), ('Hybrid')


-- Q14: Insert a new product with the following details:
--      product_name = 'Santa Cruz Bronson'
--      brand_id = (the brand_id of 'Santa Cruz' from Q12)
--      category_id = (category_id of 'Mountain' from Q13)
--      model_year = 2025
--      list_price = 4299.99

    INSERT INTO production.products 
    (product_name ,brand_id,category_id,model_year,list_price)
    VALUES('Santa cruz bronson', 10 , 8 , 2025 , 4299.99 )

    select * from production.products where product_name = 'Santa Cruz Bronson'

-- Q15: Copy all customers from California (state = 'CA') into a new table called sales.ca_customers_backup.
--      (Create the table first with the same structure as sales.customers)
DROP TABLE IF EXISTS sales.california_customers 

select * into sales.california_customers
from sales.customers 
where state ='CA'

SELECT * FROM sales.california_customers
-- ================================================================================
-- SECTION D: UPDATE STATEMENTS
-- ================================================================================

-- Q16: Update the phone number of customer with customer_id = 10 to '(555) 123-4567'.
UPDATE sales.customers 
SET phone = '(555) 123_4567'
WHERE customer_id = 10

select phone from sales.customers
where customer_id = 10

-- Q17: Increase the list price of all products in the 'Road' category by 8%.

SELECT category_id,category_name
FROM production.categories
WHERE category_name LIKE '%Road%';

SELECT product_name, list_price,category_id
FROM production.products
WHERE category_id = 7 or category_id=9

UPDATE production.products
SET list_price = (list_price * 1.08)
WHERE category_id in (7,9) 

select list_price from production.products where category_id  in (7,9)

-- Q18: Mark all orders that have status = 4 (Completed) and shipped_date IS NULL 
--      to set shipped_date = order_date + 3 days.
UPDATE sales.orders  
SET shipped_date = DATEADD(day,3,order_date)
WHERE order_status = 4
 
 select order_id , order_status
 from sales.orders 
 where order_status = 4

-- Q19: Set the manager_id of all staffs working at store_id = 1 to staff_id = 5 
--      (assume staff_id 5 is the manager of that store).
UPDATE sales.staffs
SET manager_id = 5
WHERE store_id = 1
AND staff_id <> 5;

select staff_id ,manager_id
from sales.staffs 
where manager_id=5

-- Q20: Update the discount for order_items where order_id = 100 and item_id = 2 to 0.15 (15%).
UPDATE sales.order_items 
SET discount = 0.15
WHERE order_id = 100 and item_id = 2

select discount from sales.order_items
where order_id = 100 and item_id = 2

-- ================================================================================
-- SECTION E: DELETE STATEMENTS
-- ================================================================================

-- Q21: Delete the brand 'Santa Cruz' you inserted in Q12.

DELETE FROM production.brands 
where brand_name = 'santa cruz'

select * from production.brands where brand_id =10

-- Q22: Delete all order_items that have quantity = 0.

DELETE FROM sales.order_items 
WHERE quantity = 0

select quantity from sales.order_items where quantity > 0

-- Q23: Delete all customers who have never placed an order (use subquery with NOT EXISTS).
DELETE FROM sales.customers 
WHERE NOT EXISTS ( 
SELECT 1
FROM sales.orders 
where sales.orders.customer_id = sales.customers .customer_id
)
SELECT * FROM sales.customers c
WHERE NOT EXISTS (
SELECT 1 
FROM sales.orders o
WHERE o.customer_id = c.customer_id
)
-- Q24: Delete all products that have list_price > 10000 and model_year < 2020.

DELETE FROM production.products
WHERE list_price > 10000 and model_year <2020

select list_price,
model_year
from production.products 

-- Q25: Delete the loyalty_programs table you created in Q6 (clean up).

alter table sales.customers drop constraint fk_loyalty_program_id

-- ================================================================================
-- SECTION F: COMBINED & CHALLENGE QUESTIONS
-- ================================================================================

-- Q26: Write a single transaction that:
--      1. Creates a new store called 'Downtown LA'
--      2. Adds 3 new staff members to that store
--      3. Inserts 100 units of product_id = 1 into stocks for that store
--      (ROLLBACK if any step fails)

BEGIN TRANSACTION;
BEGIN TRY
   
    INSERT INTO sales.stores (store_name) 
    VALUES ('Downtown LA');
    
   
    DECLARE @NewStoreId INT = SCOPE_IDENTITY();

    
    INSERT INTO sales.staffs (first_name, last_name, email, phone, active, store_id)
    VALUES 
    ('Staff1', 'Alpha', 'staff1@test.com', '12345', 1, @NewStoreId),
    ('Staff2', 'Beta', 'staff2@test.com', '67890', 1, @NewStoreId),
    ('Staff3', 'Gamma', 'staff3@test.com', '54321', 1, @NewStoreId);

    
    INSERT INTO production.stocks (store_id, product_id, quantity)
    VALUES (@NewStoreId, 1, 100);

    COMMIT TRANSACTION;
    PRINT 'Transaction Successful';
END TRY
BEGIN CATCH

    ROLLBACK TRANSACTION;
    PRINT 'transaction failed! Error:' + ERROR_MESSAGE() ;
    END CATCH ;

-- Q27: Change the schema of sales.order_items: add a new column 'tax_amount' DECIMAL(8,2) DEFAULT 0.00,
--      then update it to be (list_price * quantity * discount * 0.08) for all existing rows.
ALTER TABLE sales.order_items 
ADD tax_amount DECIMAL(8,2) DEFAULT 0.00 WITH VALUES

UPDATE sales.order_items 
SET tax_amount = list_price * quantity *discount *0.08

-- Q28: Identify and delete duplicate email addresses in sales.customers (keeping the smallest customer_id).
WITH CTE_duplicates AS ( 
SELECT customer_id, email,
       ROW_NUMBER () OVER (PARTITION BY email ORDER BY customer_id ASC) AS RowNum
       FROM sales.customers
       )
       DELETE FROM CTE_duplicates 
       WHERE RowNum >1 
-- Q29: Archive all orders from year 2020 or older: 
--      Insert them into a new table sales.orders_archive, then delete from sales.orders.
SELECT * INTO sales.orders_archive 
FROM sales.orders 
WHERE YEAR(order_date) <=2020;

DELETE FROM sales.orders 
WHERE YEAR(order_date) <=2020
-- Q30: Add a CHECK constraint to production.products ensuring list_price >= 0 AND model_year BETWEEN 1900 AND YEAR(GETDATE())+1.
ALTER TABLE production.products 
ADD CONSTRAINT CHK_product_price_year
CHECK(
list_price >=0
AND
model_year BETWEEN 1900 AND (YEAR(GETDATE()) + 1)
)
-- ================================================================================
-- END OF HOMEWORK QUESTIONS
-- ================================================================================E