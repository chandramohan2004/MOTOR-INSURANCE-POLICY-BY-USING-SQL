create database motor;

use motor;

CREATE TABLE mot_user (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    usertype ENUM('Admin', 'Broker', 'SalesAgent', 'Customer') NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(50),
    password_hash VARCHAR(255) NOT NULL,
    status ENUM('active', 'inactive') DEFAULT 'active',
    added_on DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO mot_user (usertype, first_name, last_name, email, phone, password_hash) VALUES
('Broker','Raj','Sharma','raj.sharma@example.com','9811111111','hash1'),
('Broker','Amit','Verma','amit.verma@example.com','9822222222','hash2'),
('Broker','Sanjay','Gupta','sanjay.gupta@example.com','9833333333','hash3'),
('SalesAgent','Anita','Kumar','anita.kumar@example.com','9844444444','hash4'),
('SalesAgent','Kiran','Patil','kiran.patil@example.com','9855555555','hash5'),
('Customer','Suresh','Patel','suresh.patel@example.com','9866666666','hash6'),
('Customer','Meena','Joshi','meena.joshi@example.com','9877777777','hash7'),
('Customer','Arun','Kumar','arun.kumar@example.com','9888888888','hash8'),
('Customer','Neha','Singh','neha.singh@example.com','9899999999','hash9'),
('Admin','System','Admin','admin@example.com','9800000000','admin123');

SELECT 
    *
FROM
    mot_user;

CREATE TABLE mot_broker (
    broker_id INT AUTO_INCREMENT PRIMARY KEY,
    broker_user_id INT NOT NULL,
    broker_org_name VARCHAR(200),
    prepaid_balance DECIMAL(12 , 2 ) DEFAULT 0.00,
    status ENUM('active', 'inactive') DEFAULT 'active',
    added_on DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (broker_user_id)
        REFERENCES mot_user (user_id)
);

INSERT INTO mot_broker (broker_user_id, broker_org_name, prepaid_balance) VALUES
(1,'Raj Insurance Brokers',50000.00),
(2,'Amit Insurance Corp',35000.00),
(3,'Sanjay Finance & Insurance',60000.00);

SELECT 
    b.broker_id,
    u.first_name,
    u.last_name,
    b.broker_org_name,
    b.prepaid_balance
FROM
    mot_broker b
        JOIN
    mot_user u ON b.broker_user_id = u.user_id;

CREATE TABLE mot_vehicle (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    make VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    body_type VARCHAR(50),
    category ENUM('Private', 'Commercial', 'Taxi', 'Motorcycle', 'Sports') NOT NULL,
    color VARCHAR(50),
    manufacture_year YEAR,
    reg_no VARCHAR(50) UNIQUE
);

INSERT INTO mot_vehicle (make, model, body_type, category, color, manufacture_year, reg_no) VALUES
('Toyota','Corolla','Sedan','Private','White',2018,'KA01AB1234'),
('Honda','Civic','Sedan','Private','Black',2020,'MH01CD5678'),
('Ford','EcoSport','SUV','Private','Red',2019,'DL02EF2345'),
('Hyundai','i20','Hatchback','Private','Blue',2021,'KA05GH9876'),
('Tata','Nexon','SUV','Commercial','Silver',2020,'GJ18IJ1122'),
('Maruti','Swift','Hatchback','Private','Grey',2017,'TN07KL3344'),
('Toyota','Innova','MUV','Taxi','Silver',2018,'AP09MN4455'),
('Mahindra','Bolero','SUV','Commercial','Brown',2022,'RJ14OP7788');

SELECT 
    *
FROM
    mot_vehicle;

CREATE TABLE mot_product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_code VARCHAR(50) UNIQUE NOT NULL,
    product_name VARCHAR(120) NOT NULL,
    base_rate DECIMAL(6 , 4 ),
    description TEXT,
    status ENUM('active', 'inactive') DEFAULT 'active',
    added_on DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO mot_product (product_code, product_name, base_rate, description) VALUES
('COMPREHENSIVE','Comprehensive Cover',0.035,'Full vehicle insurance with wide protection'),
('TPL','Third Party Liability',0.0125,'Basic third-party cover'),
('BASIC','Basic Limited Cover',0.020,'Low-cost product with limited coverage'),
('DELUXE','Deluxe Comprehensive',0.040,'Premium product with add-ons and benefits');

SELECT 
    *
FROM
    mot_product;

CREATE TABLE mot_quote (
    quote_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    broker_id INT,
    product_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    sum_insured DECIMAL(14 , 2 ) NOT NULL,
    premium_base DECIMAL(14 , 2 ),
    tax_amount DECIMAL(14 , 2 ),
    premium_final DECIMAL(14 , 2 ),
    currency VARCHAR(10) DEFAULT 'INR',
    status ENUM('QUOTE', 'PENDING_PAYMENT', 'PAID') DEFAULT 'QUOTE',
    created_on DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)
        REFERENCES mot_user (user_id),
    FOREIGN KEY (broker_id)
        REFERENCES mot_broker (broker_id),
    FOREIGN KEY (product_id)
        REFERENCES mot_product (product_id),
    FOREIGN KEY (vehicle_id)
        REFERENCES mot_vehicle (vehicle_id)
);

INSERT INTO mot_quote (user_id, broker_id, product_id, vehicle_id, sum_insured, premium_base, tax_amount, premium_final, status) VALUES
(6,1,1,1,600000,21000,3780,24780,'PAID'),
(7,2,2,2,400000,5000,900,5900,'PAID'),
(8,3,3,3,550000,11000,1980,12980,'QUOTE'),
(9,1,4,4,700000,28000,5040,33040,'PENDING_PAYMENT'),
(6,2,1,5,300000,10500,1890,12390,'PAID'),
(7,3,4,6,800000,32000,5760,37760,'PAID'),
(8,1,2,7,900000,11250,2025,13275,'QUOTE'),
(9,2,1,8,650000,22750,4095,26845,'PAID');

SELECT 
    q.quote_id,
    u.first_name AS customer,
    b.broker_org_name,
    v.make,
    v.model,
    p.product_name,
    q.premium_final,
    q.status
FROM
    mot_quote q
        JOIN
    mot_user u ON q.user_id = u.user_id
        JOIN
    mot_broker b ON q.broker_id = b.broker_id
        JOIN
    mot_vehicle v ON q.vehicle_id = v.vehicle_id
        JOIN
    mot_product p ON q.product_id = p.product_id;

CREATE TABLE mot_policy (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    quote_id INT NOT NULL,
    policy_no VARCHAR(50) UNIQUE NOT NULL,
    inception_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    status ENUM('ACTIVE', 'EXPIRED', 'CANCELLED') DEFAULT 'ACTIVE',
    issued_on DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (quote_id)
        REFERENCES mot_quote (quote_id)
);

INSERT INTO mot_policy (quote_id, policy_no, inception_date, expiry_date, status) VALUES
(1,'POL-2025-0001','2025-01-01','2026-01-01','ACTIVE'),
(2,'POL-2025-0002','2025-02-15','2026-02-15','ACTIVE'),
(5,'POL-2025-0003','2025-03-20','2026-03-20','ACTIVE'),
(6,'POL-2025-0004','2025-04-10','2026-04-10','ACTIVE'),
(8,'POL-2025-0005','2025-05-05','2026-05-05','ACTIVE');

SELECT 
    p.policy_no,
    u.first_name AS customer,
    v.make,
    v.model,
    pr.product_name,
    p.inception_date,
    p.expiry_date,
    p.status
FROM
    mot_policy p
        JOIN
    mot_quote q ON p.quote_id = q.quote_id
        JOIN
    mot_user u ON q.user_id = u.user_id
        JOIN
    mot_vehicle v ON q.vehicle_id = v.vehicle_id
        JOIN
    mot_product pr ON q.product_id = pr.product_id;

SHOW TABLES;


-- List all customers’ names and emails.
SELECT first_name, last_name, email
FROM mot_user
WHERE usertype = 'Customer';

-- Display all vehicles (make, model, color, year).
SELECT make, model, color, manufacture_year
FROM mot_vehicle;

-- Show all insurance products.
SELECT product_code, product_name, base_rate
FROM mot_product;

-- Find the total premium collected from all PAID quotes.
SELECT SUM(premium_final) AS total_premium
FROM mot_quote
WHERE status = 'PAID';

-- Find the average sum insured of all quotes.
SELECT AVG(sum_insured) AS avg_sum_insured
FROM mot_quote;

-- Count how many quotes each broker has created.
SELECT broker_id, COUNT(*) AS total_quotes
FROM mot_quote
GROUP BY broker_id;

-- Show total premium per broker, only if > 30,000.
SELECT broker_id, SUM(premium_final) AS total_premium
FROM mot_quote
WHERE status='PAID'
GROUP BY broker_id
HAVING SUM(premium_final) > 30000;

-- Find number of policies issued per product type.
SELECT p.product_name, COUNT(*) AS total_policies
FROM mot_policy pol
JOIN mot_quote q ON pol.quote_id = q.quote_id
JOIN mot_product p ON q.product_id = p.product_id
GROUP BY p.product_name;

-- Show all issued policies with customer name, vehicle, product, and policy number.
SELECT pol.policy_no, u.first_name, u.last_name, v.make, v.model, pr.product_name
FROM mot_policy pol
JOIN mot_quote q ON pol.quote_id = q.quote_id
JOIN mot_user u ON q.user_id = u.user_id
JOIN mot_vehicle v ON q.vehicle_id = v.vehicle_id
JOIN mot_product pr ON q.product_id = pr.product_id;

-- Display all quotes with broker org name and premium_final.
SELECT q.quote_id, b.broker_org_name, q.premium_final, q.status
FROM mot_quote q
JOIN mot_broker b ON q.broker_id = b.broker_id;

-- Find quotes with premium higher than average.
SELECT quote_id, premium_final
FROM mot_quote
WHERE premium_final > (SELECT AVG(premium_final) FROM mot_quote);

-- List all customers who have at least one active policy.
SELECT DISTINCT u.user_id, u.first_name, u.last_name
FROM mot_user u
WHERE u.usertype = 'Customer'
AND u.user_id IN (
  SELECT q.user_id
  FROM mot_policy p
  JOIN mot_quote q ON p.quote_id = q.quote_id
  WHERE p.status = 'ACTIVE'
);

-- Get all quotes where premium_final is between 10,000 and 25,000.
SELECT quote_id, premium_final
FROM mot_quote
WHERE premium_final BETWEEN 10000 AND 25000;

-- Find all users whose first name starts with 'A'.
SELECT first_name, last_name, email
FROM mot_user
WHERE first_name LIKE 'A%';

-- Display the latest 3 quotes based on created_on.
SELECT quote_id, user_id, premium_final, created_on
FROM mot_quote
ORDER BY created_on DESC
LIMIT 3;
