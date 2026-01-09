CREATE DATABASE multivendor_saas;
USE multivendor_saas;

-- Table: SubscriptionPlan
-- Purpose: Stores subscription plans for vendors

CREATE TABLE SubscriptionPlan (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    duration INT NOT NULL,
    features TEXT
);

-- Table: Product
-- Purpose: Stores product information listed by vendors

CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    status ENUM('active','inactive') NOT NULL
);

-- Table: Category
-- Purpose: Stores product categories

CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT
);

-- Table: Vendor
-- Purpose: Stores vendor details and subscription info

CREATE TABLE Vendor (
    vendor_id INT AUTO_INCREMENT PRIMARY KEY,
    business_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    subscription_plan_id INT NOT NULL,

    CONSTRAINT fk_vendor_subscription
        FOREIGN KEY (subscription_plan_id)
        REFERENCES SubscriptionPlan(plan_id)
);

-- Table: ProductCategory
-- Purpose: Resolves M:N relationship between Product
-- and Category

CREATE TABLE ProductCategory (
    product_id INT NOT NULL,
    category_id INT NOT NULL,

    PRIMARY KEY (product_id, category_id),

    CONSTRAINT fk_pc_product
        FOREIGN KEY (product_id)
        REFERENCES Product(product_id),

    CONSTRAINT fk_pc_category
        FOREIGN KEY (category_id)
        REFERENCES Category(category_id)
);

-- Insert Basic subscription plan
INSERT INTO SubscriptionPlan (plan_name, price, duration, features)
VALUES ('Basic', 999.00, 30, 'Basic vendor features');

-- Insert new vendor SmartTech Ltd. under Basic plan
INSERT INTO Vendor (business_name, contact_person, email, phone, address, subscription_plan_id)
VALUES (
    'SmartTech Ltd.',
    'Rahim Khan',
    'rahim@smarttech.com',
    '017XXXXXXXX',
    'Dhaka, Bangladesh',
    (SELECT plan_id FROM SubscriptionPlan WHERE plan_name = 'Basic')
);

-- Insert Electronics category
INSERT INTO Category (category_name, description)
VALUES ('Electronics', 'Electronic devices and gadgets');

-- Insert Laptop product belonging to SmartTech Ltd.
INSERT INTO Product (product_name, description, price, stock_quantity, status, vendor_id)
VALUES (
    'Laptop',
    'High performance laptop',
    75000.00,
    10,
    'active',
    (SELECT vendor_id FROM Vendor WHERE business_name = 'SmartTech Ltd.')
);
ALTER TABLE Product
ADD COLUMN vendor_id INT NOT NULL;

ALTER TABLE Product
ADD CONSTRAINT fk_product_vendor
FOREIGN KEY (vendor_id)
REFERENCES Vendor(vendor_id);

-- Insert Laptop product belonging to SmartTech Ltd.
INSERT INTO Product (product_name, description, price, stock_quantity, status, vendor_id)
VALUES (
    'Laptop',
    'High performance laptop',
    75000.00,
    10,
    'active',
    (SELECT vendor_id FROM Vendor WHERE business_name = 'SmartTech Ltd.')
);

-- Assign Laptop product to Electronics category
INSERT INTO ProductCategory (product_id, category_id)
VALUES (
    (SELECT product_id FROM Product WHERE product_name = 'Laptop'),
    (SELECT category_id FROM Category WHERE category_name = 'Electronics')
);

-- Update stock quantity of Laptop product
UPDATE Product
SET stock_quantity = 15
WHERE product_name = 'Laptop';

-- Table: Customer
-- Purpose: Stores customer information


CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    address TEXT
);

-- Delete customer with specific email
DELETE FROM Customer
WHERE email = 'oldcustomer@gmail.com';

-- Display all vendors along with their subscription plan name and price
SELECT 
    v.vendor_id,
    v.business_name,
    sp.plan_name,
    sp.price
FROM Vendor v
JOIN SubscriptionPlan sp
ON v.subscription_plan_id = sp.plan_id;

INSERT INTO Product (product_name, description, price, stock_quantity, status, vendor_id)
VALUES (
    'Dessktop',
    'High performance laptop',
    95000.00,
    10,
    'active',
    (SELECT vendor_id FROM Vendor WHERE business_name = 'SmartTech Ltd.')
);

-- Find all products under the Electronics category
SELECT 
    p.product_name,
    p.price,
    p.stock_quantity
FROM Product p
JOIN ProductCategory pc
    ON p.product_id = pc.product_id
JOIN Category c
    ON pc.category_id = c.category_id
WHERE c.category_name = 'Electronics';

-- List all orders placed by customer Karim Uddin
CREATE TABLE `Order` (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    order_date DATETIME,
    total_amount DECIMAL(10,2),
    status VARCHAR(50),
    customer_id INT,
    CONSTRAINT fk_order_customer FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id)
);

CREATE TABLE OrderItem (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    subtotal DECIMAL(10,2),
    CONSTRAINT fk_orderitem_order FOREIGN KEY (order_id)
        REFERENCES `Order`(order_id),
    CONSTRAINT fk_orderitem_product FOREIGN KEY (product_id)
        REFERENCES Product(product_id)
);

CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    method ENUM('Card','Bkash','PayPal','Cash on Delivery'),
    amount DECIMAL(10,2),
    payment_date DATETIME,
    status VARCHAR(50),
    CONSTRAINT fk_payment_order FOREIGN KEY (order_id)
        REFERENCES `Order`(order_id)
);

-- List all orders placed by customer Karim Uddin
-- Insert customer Karim Uddin
INSERT INTO Customer (name, email, phone, address)
VALUES ('Karim Uddin', 'karim@gmail.com', '018XXXXXXXX', 'Dhaka, Bangladesh');

-- Insert order for customer Karim Uddin
INSERT INTO `Order` (order_date, total_amount, status, customer_id)
VALUES (
    NOW(),
    75000.00,
    'Completed',
    (SELECT customer_id FROM Customer WHERE name = 'Karim Uddin')
);

-- Insert payment for order_id = 1 (or latest order)
INSERT INTO Payment (order_id, method, amount, payment_date, status)
VALUES (1, 'Bkash', 75000.00, NOW(), 'Paid');

SELECT o.order_id, o.order_date, o.total_amount, o.status
FROM `Order` o
JOIN Customer c ON o.customer_id = c.customer_id
WHERE c.name = 'Karim Uddin';

-- Show payment details for order_id = 1
SELECT 
    method,
    amount,
    status
FROM Payment
WHERE order_id = 1;

INSERT INTO Product (product_name, price, stock_quantity, status, vendor_id)
VALUES
('Laptop', 75000, 20, 'Active', 1),
('Smartphone', 45000, 30, 'Active', 1),
('Headphones', 3500, 50, 'Active', 1),
('Smart Watch', 8000, 25, 'Active', 1),
('Keyboard', 2500, 40, 'Active', 1),
('Mouse', 1200, 60, 'Active', 1),
('Monitor', 18000, 15, 'Active', 1);

SELECT * FROM Category;

INSERT INTO Category (category_name, description)
VALUES ('Electronics', 'Electronic devices and accessories');

SELECT product_id, product_name FROM Product;

SELECT category_id FROM Category WHERE category_name = 'Electronics';

INSERT INTO `Order` (order_date, total_amount, status, customer_id)
VALUES
(NOW(), 90000, 'Completed', 1),
(NOW(), 60000, 'Completed', 1);

INSERT INTO OrderItem (order_id, product_id, quantity, unit_price, subtotal)
VALUES
(1, 1, 2, 75000, 150000),   -- Laptop
(1, 2, 1, 45000, 45000),    -- Smartphone
(1, 3, 3, 3500, 10500),     -- Headphones
(2, 2, 2, 45000, 90000),    -- Smartphone
(2, 4, 1, 8000, 8000),      -- Smart Watch
(2, 5, 4, 2500, 10000),     -- Keyboard
(2, 6, 5, 1200, 6000);      -- Mouse


-- Find top 5 best-selling products based on total quantity sold
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM OrderItem oi
JOIN Product p
    ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity_sold DESC
LIMIT 5;
