CREATE DATABASE rikkei_store;
USE rikkei_store;

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    address VARCHAR(255)
);

CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10,2),
    stock INT,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    status VARCHAR(20) DEFAULT 'Pending',
    address_shipping VARCHAR(255),
    total_money DECIMAL(12,2),
    created_at DATETIME DEFAULT (CURRENT_TIMESTAMP()),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    CHECK (status IN ('Pending', 'Paid', 'Cancelled'))
);

CREATE TABLE Order_Details (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

INSERT INTO Users(full_name, phone, address)
VALUES
('Nguyen Van A', '0901111111', 'Hai Phong'),
('Tran Thi B', '0902222222', 'Ha Noi'),
('Le Van C', '0903333333', 'Da Nang'),
('Pham Thi D', '0904444444', 'Ho Chi Minh'),
('Hoang Van E', '0905555555', 'Can Tho');

INSERT INTO Categories(category_name)
VALUES
('Laptop'),
('Phone'),
('Accessory'),
('Keyboard'),
('Mouse');

INSERT INTO Products(product_name, category_id, price, stock)
VALUES
('Macbook Air M2', 1, 28000000, 10),
('iPhone 15', 2, 22000000, 15),
('AirPods Pro', 3, 5000000, 20),
('Mechanical Keyboard', 4, 1500000, 25),
('Gaming Mouse', 5, 800000, 30);

INSERT INTO Orders(user_id, status, address_shipping, total_money, created_at)
VALUES
(1, 'Paid', 'Hai Phong', 33000000, '2026-05-01 08:30:00'),
(2, 'Pending', 'Ha Noi', 22000000, '2026-05-01 10:15:00'),
(3, 'Cancelled', 'Da Nang', 5000000, '2026-05-02 09:00:00'),
(4, 'Paid', 'Ho Chi Minh', 2300000, '2026-05-02 11:20:00'),
(5, 'Pending', 'Can Tho', 28500000, '2026-05-03 14:45:00');

INSERT INTO Order_Details(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 28000000),
(2, 2, 1, 22000000),
(3, 3, 1, 5000000),
(4, 4, 1, 1500000),
(5, 5, 1, 800000);

-- Q1
SELECT o.order_id, o.created_at, u.full_name, o.total_money
FROM Orders o
JOIN Users u ON u.user_id = o.user_id;

-- Q2
SELECT *
FROM Products
WHERE category_id IN (
	SELECT category_id
    FROM Categories 
    WHERE category_name =  'Electronics'
);

-- Q3
SELECT user_id, full_name, phone
FROM Users;

-- Q4
SELECT SUM(total_money) AS total_revenue
FROM Orders;

-- Q5
SELECT o.product_id, p.product_name, SUM(o.quantity) AS total_quantity
FROM Order_Details o
JOIN Products p ON o.product_id = p.product_id
GROUP BY o.product_id;


-- Q6 
SELECT p.product_id, p.product_name, SUM(od.quantity) AS total_quantity
FROM Products p
JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity DESC
LIMIT 1;

-- Q7
SELECT o.order_id, u.full_name, o.total_money, SUM(od.quantity) AS total_products
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
JOIN Order_Details od ON o.order_id = od.order_id
GROUP BY o.order_id;


-- Q8
SELECT *
FROM Products
WHERE product_id NOT IN (
    SELECT product_id
    FROM Order_Details
);


-- Q9
SELECT u.user_id, u.full_name, COUNT(o.order_id) AS total_orders
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name;


-- Q10
SELECT *
FROM Products
WHERE price > (
    SELECT AVG(price)
    FROM Products
);


-- Q11
SELECT u.user_id, u.full_name, SUM(o.total_money) AS total_spending
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name
HAVING SUM(o.total_money) > (
    SELECT AVG(user_total)
    FROM (
        SELECT SUM(total_money) AS user_total
        FROM Orders
        GROUP BY user_id
    ) AS avg_table
);


-- Q12
SELECT *
FROM Orders
WHERE total_money = (
    SELECT MAX(total_money)
    FROM Orders
);


-- Q13
SELECT c.category_id, c.category_name, SUM(od.quantity * od.unit_price) AS total_revenue
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
ORDER BY total_revenue DESC
LIMIT 1;


-- Q14
SELECT p.product_id, p.product_name, SUM(od.quantity) AS total_quantity
FROM Products p
JOIN Order_Details od ON p.product_id = od.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity DESC, p.product_id ASC
LIMIT 3;


-- Q15
SELECT *
FROM Users
WHERE user_id NOT IN (
    SELECT user_id
    FROM Orders
);