Use Retail_Store;

#### Level 1: Basics

-- Q(1). Retrieve customer names and emails for email marketing

select name as Customer_Name, email from customers;

-- Q(2). View complete product catalog with all available details

select * from products;

-- Q(3). List all unique product categories

select DISTINCT category from products;

-- Q(4). Show all products priced above ₹1,000

select * from products where price>1000;

-- Q(5). Display products within a mid-range price bracket (₹2,000 to ₹5,000)

select * from products where price BETWEEN 2000 And 5000;
-- [OR]
select * from products where price>=2000 And price<=5000;

-- Q(6). Fetch data for specific customer IDs (e.g., from loyalty program list)

select * from customers where customer_id IN (1,5,7,12,16);

-- Q(7). Identify customers whose names start with the letter ‘A’

select * from customers where name LIKE "A%";

-- Q(8). List electronics products priced under ₹3,000

select * from products where category = "Electronics" and price<3000;

-- Q(9). Display product names and prices in descending order of price

select name, price from products Order by price desc;

-- Q(10). Display product names and prices, sorted by price and then by name

select name, price from products order by price DESC, name ASC;


### Level 2: Filtering and Formatting

-- Q(1). Retrieve orders where customer information is missing (possibly due to data migration or deletion)

select * from orders where customer_id IS NULL;

-- Q(2). Display customer names and emails using column aliases for frontend readability

select name as Customer_Name, email as Email_Address from customers;

-- Q(3). Calculate total value per item ordered by multiplying quantity and item price

select order_id,product_id, (quantity * item_price) as Total_Value from order_items;

-- Q(4). Combine customer name and phone number in a single column

select name, phone, CONCAT(name," ",phone) as Contact_List from customers;

-- Q(5). Extract only the date part from order timestamps for date-wise reporting

select order_id, DATE(order_date) as Order_Date from orders;

-- Q(6). List products that do not have any stock left

select product_id, name, stock_quantity from products where stock_quantity = 0;


### Level 3: Aggregations

-- Q(1). Count the total number of orders placed

select COUNT(*) as Total_Orders from orders;

-- Q(2). Calculate the total revenue collected from all orders

select SUM(total_amount) as Total_Revenue from orders;

-- Q(3). Calculate the average order value

select Round(AVG(total_amount),2) as Average_Order_Value from orders;

-- Q(4). Count the number of customers who have placed at least one order

select COUNT(Distinct customer_id) as Active_Customer from orders;

-- Q(5). Find the number of orders placed by each customer

select customer_id, COUNT(order_id) as No_of_Orders from orders Group by customer_id;

-- Q(6). Find total sales amount made by each customer

select customer_id, SUM(total_amount) as Total_Spent from orders Group by customer_id;

-- Q(7). List the number of products sold per category

select P.category, COUNT(OI.quantity) as Total_Sold_Products 
from products P INNER JOIN order_items OI
on P.product_id = OI.product_id Group by P.category;

-- Q(8). Find the average item price per category

select category, Round(AVG(price),2) as Avg_Item_Price from products Group by category;

-- Q(9). Show number of orders placed per day

select DATE(order_date) as _Date_, COUNT(order_id) as No_of_Orders from orders 
Group by _Date_ Order by _Date_;

-- Q(10). List total payments received per payment method

select method, SUM(amount_paid) as Total_Payment from payments Group by method;


### Level 4: Multi-Table Queries (JOINS)

-- Q(1). Retrieve order details along with the customer name (INNER JOIN)

select C.Customer_id, O.order_id, C.name as Customer_Name, O.order_date, O.status, O.total_amount
from customers C INNER JOIN orders O 
on C.customer_id = O.customer_id;

-- Q(2). Get list of products that have been sold (INNER JOIN with order_items)

select DISTINCT(P.product_id), P.name as Product_Name, P.category
from products P INNER JOIN order_items OI
on P.product_id = OI.product_id;

-- Q(3). List all orders with their payment method (INNER JOIN)

select O.order_id, O.total_amount, PT.method as Payment_Method
from orders O INNER JOIN payments PT 
on O.order_id = PT.order_id Order by O.order_id;

-- Q(4). Get list of customers and their orders (LEFT JOIN)

select C.customer_id, C.name as Customer_Name, O.order_id, DATE(O.order_date) as Order_Date
from customers C LEFT JOIN orders O 
on C.customer_id = O.customer_id;

-- Q(5). List all products along with order item quantity (LEFT JOIN)

select P.product_id, P.name as Product_Name, OI.quantity
from products P LEFT JOIN order_items OI 
on P.product_id = OI.product_id;

-- Q(6). List all payments including those with no matching orders (RIGHT JOIN)

select PT.payment_id, PT.amount_paid, O.order_id
from orders O RIGHT JOIN payments PT
on O.order_id =PT.order_id;


-- Q(7). Combine data from three tables: customer, order, and payment

select C.customer_id, C.name as Customer_Name, O.order_id, O.total_amount, 
PT.method as Payment_Method, DATE(PT.payment_date) as Payment_Date
from customers C INNER JOIN orders O on C.customer_id = O.customer_id
INNER JOIN payments PT on O.order_id = PT.order_id;


### Level 5: Subqueries (Inner Queries)

-- Q(1). List all products priced above the average product price 

select product_id, name as Product_Name, price from products
WHERE price > (select Round(AVG(price),2) from products);

-- Q(2). Find customers who have placed at least one order 

select customer_id, name as Customer_Name from customers
WHERE customer_id IN (select DISTINCT(customer_id) from orders);

-- Q(3). Show orders whose total amount is above the average for that customer

select order_id, customer_id, total_amount from orders
WHERE total_amount > (select Round(AVG(total_amount),2) from orders);

-- Q(4). Display customers who haven’t placed any orders 

select customer_id, name as Customer_Name from customers
WHERE customer_id NOT IN (select customer_id from orders);

-- Q(5). Show products that were never ordered
 
select product_id, name as Product_Name from products
WHERE product_id NOT IN (select product_id from order_items);

-- Q(6). Show highest value order per customer 

select order_id, customer_id, total_amount as Total_Amount from orders
WHERE total_amount = (select Max(total_amount) from orders);

-- [OR]
select order_id, customer_id,  total_amount from orders Order by Total_Amount desc limit 1;

-- Q(7). Highest Order Per Customer (Including Names) 

select C.customer_id, C.name as Customer_Name, O.order_id, O.total_amount
from customers C INNER JOIN orders O 
on C.customer_id = O.customer_id
WHERE total_amount = (select MAX(total_amount) from orders);

-- [OR]
select C.customer_id, C.name as Customer_Name, O.order_id, O.total_amount
from customers C INNER JOIN orders O 
on C.customer_id = O.customer_id Order by O.total_amount desc limit 1;


### Level 6: Set Operations

-- Q(1). List all customers who have either placed an order or written a product review 

select customer_id from orders 
UNION 
select customer_id from product_reviews;

-- [OR]
select customer_id, name as Customer_Name from customers 
WHERE customer_id IN 
(select customer_id from orders
UNION
select customer_id from product_reviews);

-- Q(2). List all customers who have placed an order as well as reviewed a product 

select O.customer_id, O.order_id, PR.review_text
from orders O INNER JOIN product_reviews PR 
on O.customer_id = PR.customer_id Order by customer_id;

-- [OR]
select DISTINCT(customer_id) from orders WHERE customer_id IN (select customer_id from product_reviews);



