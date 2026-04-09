-- Database Create 
CREATE DATABASE credit_card_fraud_analysis;
USE credit_card_fraud_analysis;

-- Tables Create 
CREATE TABLE users (
user_id INT PRIMARY KEY,
full_name VARCHAR(100),
city VARCHAR(50),
age INT,
card_type VARCHAR(20)
);

-- Transactions Table
CREATE TABLE transactions (
transaction_id INT PRIMARY KEY,
user_id INT,
transaction_time DATETIME,
amount DECIMAL(10,2),
location VARCHAR(50),
merchant_category VARCHAR(50),
device_type VARCHAR(30),
payment_mode VARCHAR(20),
status VARCHAR(20),
FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- Insert Sample Data

-- Users Data
INSERT INTO users(user_id, full_name, city, age, card_type) VALUES
(1, 'Aarav Sharma', 'Jaipur', 23, 'Visa'),
(2, 'Priya Mehta', 'Delhi', 28, 'MasterCard'),
(3, 'Rohan Verma', 'Mumbai', 35, 'Visa'),
(4, 'Sneha Kapoor', 'Bangalore', 31, 'Rupay'),
(5, 'Kunal Singh', 'Pune', 26, 'Visa'),
(6, 'Ananya Gupta', 'Chennai', 29, 'MasterCard'),
(7, 'Mohit Jain', 'Jaipur', 40, 'Visa'),
(8, 'Neha Yadav', 'Delhi', 24, 'Rupay');

-- Transactions Data
INSERT INTO transactions 
(transaction_id, user_id, transaction_time, amount, location, merchant_category, device_type, payment_mode, status)VALUE
(101, 1, '2026-04-01 09:15:00', 1200.00, 'Jaipur', 'Groceries', 'Mobile', 'UPI', 'Legit'),
(102, 1, '2026-04-01 11:45:00', 850.00, 'Jaipur', 'Food', 'Mobile', 'Card', 'Legit'),
(103, 1, '2026-04-01 02:10:00', 65000.00, 'Mumbai', 'Electronics', 'Laptop', 'Card', 'Fraud'),
(104, 2, '2026-04-02 14:30:00', 2200.00, 'Delhi', 'Shopping', 'Mobile', 'Card', 'Legit'),
(105, 2, '2026-04-02 14:35:00', 2400.00, 'Delhi', 'Shopping', 'Mobile', 'Card', 'Legit'),
(106, 2, '2026-04-02 14:40:00', 2500.00, 'Delhi', 'Shopping', 'Mobile', 'Card', 'Legit'),
(107, 3, '2026-04-03 22:15:00', 18000.00, 'Mumbai', 'Travel', 'Laptop', 'Card', 'Legit'),
(108, 3, '2026-04-03 22:18:00', 75000.00, 'Kolkata', 'Jewelry', 'Laptop', 'Card', 'Fraud'),
(109, 4, '2026-04-04 01:25:00', 54000.00, 'Bangalore', 'Electronics', 'Tablet', 'Card', 'Fraud'),
(110, 4, '2026-04-04 10:00:00', 900.00, 'Bangalore', 'Food', 'Mobile', 'UPI', 'Legit'),
(111, 5, '2026-04-05 08:20:00', 1300.00, 'Pune', 'Groceries', 'Mobile', 'UPI', 'Legit'),
(112, 5, '2026-04-05 08:25:00', 1400.00, 'Pune', 'Groceries', 'Mobile', 'UPI', 'Legit'),
(113, 5, '2026-04-05 08:30:00', 1600.00, 'Pune', 'Groceries', 'Mobile', 'UPI', 'Legit'),
(114, 6, '2026-04-06 03:45:00', 82000.00, 'Hyderabad', 'Luxury', 'Laptop', 'Card', 'Fraud'),
(115, 6, '2026-04-06 12:15:00', 2000.00, 'Chennai', 'Shopping', 'Mobile', 'UPI', 'Legit'),
(116, 7, '2026-04-07 18:00:00', 3500.00, 'Jaipur', 'Fuel', 'Mobile', 'Card', 'Legit'),
(117, 7, '2026-04-07 18:05:00', 3600.00, 'Jaipur', 'Fuel', 'Mobile', 'Card', 'Legit'),
(118, 7, '2026-04-07 18:10:00', 3700.00, 'Delhi', 'Fuel', 'Laptop', 'Card', 'Fraud'),
(119, 8, '2026-04-08 23:50:00', 1100.00, 'Delhi', 'Food', 'Mobile', 'UPI', 'Legit'),
(120, 8, '2026-04-08 23:55:00', 92000.00, 'Goa', 'Luxury', 'Tablet', 'Card', 'Fraud');

-- Basic Data Check Queries
SELECT * FROM users;
SELECT * FROM transactions;


-- Fraud Analysis Queries

-- A. Total Transactions
SELECT COUNT(*) AS total_transactions
FROM transactions;

-- B. Total Fraud Transactions
SELECT COUNT(*) AS total_fraud_transactions
FROM transactions
WHERE status = 'Fraud';

-- C. Fraud Percentage
SELECT ROUND(SUM(CASE WHEN status = 'Fraud' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
2) AS fraud_percentage FROM transactions;

-- High Amount Suspicious Transactions
SELECT * FROM transactions WHERE amount > 50000 ORDER BY amount DESC;

-- Odd Hours Transactions  (Fraud mostly night me ho sakta hai)
SELECT * FROM transactions WHERE HOUR(transaction_time) BETWEEN 1 AND 5 ORDER BY transaction_time;

-- User-wise Fraud Count
SELECT user_id, COUNT(*) AS total_fraud_count FROM transactions WHERE status = 'Fraud' GROUP BY user_id ORDER BY total_fraud_count DESC;

-- Location-wise Fraud Analysis
SELECT location, count(*) AS fraud_count FROM transactions WHERE status='Fraud' GROUP BY location ORDER BY fraud_count DESC;

-- Merchant Category Fraud Analysis
select merchant_category, count(*) AS fraud_count FROM transactions WHERE status='Fraud' GROUP BY merchant_category ORDER BY fraud_count DESC;

-- Device-wise Fraud Analysis
SELECT device_type, COUNT(*) AS fraud_count FROM transactions WHERE status = 'Fraud' GROUP BY device_type ORDER BY fraud_count DESC;

-- Payment Mode Analysis
SELECT payment_mode, COUNT(*) AS total_transactions, SUM(CASE WHEN status = 'Fraud' THEN 1 ELSE 0 END) AS fraud_transactions FROM transactions GROUP BY payment_mode;

-- Top Risky Users
SELECT u.user_id, u.full_name, COUNT(t.transaction_id) AS total_transactions, SUM(CASE WHEN t.status='Fraud' THEN 1 ELSE 0 END) AS fraud_transactions FROM users u JOIN transactions t ON u.user_id = t.user_id GROUP BY u.user_id, u.full_name ORDER BY fraud_transactions DESC, total_transactions DESC;

-- Fraud Rate Per User
SELECT u.user_id, u.full_name, COUNT(t.transaction_id) AS total_transactions,
    SUM(CASE WHEN t.status = 'Fraud' THEN 1 ELSE 0 END) AS fraud_count,
    ROUND(
        SUM(CASE WHEN t.status = 'Fraud' THEN 1 ELSE 0 END) * 100.0 / COUNT(t.transaction_id),
        2
    ) AS fraud_rate_percent
FROM users u
JOIN transactions t
ON u.user_id = t.user_id
GROUP BY u.user_id, u.full_name
ORDER BY fraud_rate_percent DESC;

-- Multiple Location Usage by Same User
SELECT user_id, COUNT(DISTINCT location) AS unique_locations FROM transactions GROUP BY user_id HAVING COUNT(DISTINCT location) > 1;

-- Multiple Device Usage by Same User
SELECT user_id, COUNT(DISTINCT device_type) AS unique_devices FROM transactions GROUP BY user_id HAVING COUNT(DISTINCT device_type) > 1;

-- Frequent Transactions in Short Time
SELECT user_id, DATE(transaction_time) AS txn_date, HOUR(transaction_time) AS txn_hour, COUNT(*) AS txn_count FROM transactions
GROUP BY user_id, DATE(transaction_time), HOUR(transaction_time)
HAVING COUNT(*) >= 3
ORDER BY txn_count DESC;

-- Join Query for Full Fraud Report
SELECT 
    t.transaction_id,
    u.full_name,
    u.city AS user_city,
    t.transaction_time,
    t.amount,
    t.location,
    t.merchant_category,
    t.device_type,
    t.payment_mode,
    t.status
FROM transactions t
JOIN users u
ON t.user_id = u.user_id
WHERE t.status = 'Fraud'
ORDER BY t.amount DESC;


-- Advanced Query: Rank Highest Transactions Per User
SELECT 
    user_id,
    transaction_id,
    amount,
    RANK() OVER (PARTITION BY user_id ORDER BY amount DESC) AS amount_rank
FROM transactions;


-- Advanced Query: Find Highest Transaction of Every User
WITH ranked_transactions AS (
    SELECT 
        user_id,
        transaction_id,
        amount,
        transaction_time,
        RANK() OVER (PARTITION BY user_id ORDER BY amount DESC) AS rnk
    FROM transactions
)
SELECT *
FROM ranked_transactions
WHERE rnk = 1;


-- Suspicious Rule-Based Fraud Detection Query
SELECT 
    t.transaction_id,
    t.user_id,
    t.amount,
    t.transaction_time,
    t.location,
    t.device_type,
    CASE
        WHEN t.amount > 50000 AND HOUR(t.transaction_time) BETWEEN 1 AND 5 THEN 'High Risk'
        WHEN t.amount > 50000 THEN 'Medium Risk'
        WHEN HOUR(t.transaction_time) BETWEEN 1 AND 5 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_level
FROM transactions t
ORDER BY 
    CASE
        WHEN t.amount > 50000 AND HOUR(t.transaction_time) BETWEEN 1 AND 5 THEN 1
        WHEN t.amount > 50000 THEN 2
        WHEN HOUR(t.transaction_time) BETWEEN 1 AND 5 THEN 3
        ELSE 4
    END;
    
-- Final Summary Dashboard Query
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN status = 'Fraud' THEN 1 ELSE 0 END) AS total_frauds,
    SUM(amount) AS total_amount,
    SUM(CASE WHEN status = 'Fraud' THEN amount ELSE 0 END) AS fraud_amount
FROM transactions;
    
-- Extra Important Query: City-wise Fraud Users
SELECT 
    u.city,
    COUNT(DISTINCT t.user_id) AS risky_users
FROM users u
JOIN transactions t
ON u.user_id = t.user_id
WHERE t.status = 'Fraud'
GROUP BY u.city
ORDER BY risky_users DESC;

-- View Create Karo for Fraud Transactions
CREATE VIEW fraud_transactions_view AS
SELECT 
    t.transaction_id,
    u.full_name,
    t.transaction_time,
    t.amount,
    t.location,
    t.merchant_category,
    t.device_type,
    t.payment_mode
FROM transactions t
JOIN users u
ON t.user_id = u.user_id
WHERE t.status = 'Fraud';

SELECT * FROM fraud_transactions_view;


-- Stored Procedure
DELIMITER //

CREATE PROCEDURE GetFraudTransactions()
BEGIN
    SELECT *
    FROM transactions
    WHERE status = 'Fraud';
END //

DELIMITER ;

CALL GetFraudTransactions();


-- Index for Better Performance
CREATE INDEX idx_status ON transactions(status);
CREATE INDEX idx_user_id ON transactions(user_id);
CREATE INDEX idx_transaction_time ON transactions(transaction_time);


