use banking;
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(50) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100),
    city VARCHAR(30)
);
CREATE TABLE Account (
    account_id INT PRIMARY KEY,
    customer_id INT,
    account_type VARCHAR(20),
    balance DECIMAL(12,2) DEFAULT 0,
    opening_date DATE,
    FOREIGN KEY (customer_id)
    REFERENCES Customer(customer_id)
);
CREATE TABLE Branch (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(50),
    branch_city VARCHAR(30),
    IFSC_code VARCHAR(20) UNIQUE
);
CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT,
    transaction_type VARCHAR(20),
    amount DECIMAL(12,2),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id)
    REFERENCES Account(account_id)
);
CREATE TABLE Loan (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    loan_type VARCHAR(30),
    loan_amount DECIMAL(12,2),
    interest_rate DECIMAL(5,2),
    loan_status VARCHAR(20),
    FOREIGN KEY (customer_id)
    REFERENCES Customer(customer_id)
);
INSERT INTO Customer
(customer_name, phone, email, city)
VALUES
('Ajay', '9876543210', 'ajay@gmail.com', 'Hyderabad'),
('Ashok', '9876543211', 'ashok@gmail.com', 'Guntur'),
('Naveen', '9876543212', 'naveen@gmail.com', 'Vijayawada'),
('Rahul', '9876543213', 'rahul@gmail.com', 'Chennai'),
('Kiran', '9876543214', 'kiran@gmail.com', 'Bangalore');
INSERT INTO Account
(account_id, customer_id, account_type, balance, opening_date)
VALUES
(101, 1, 'Savings', 25000, '2026-01-10'),
(102, 2, 'Current', 50000, '2026-02-15'),
(103, 3, 'Savings', 35000, '2026-03-20'),
(104, 4, 'Savings', 40000, '2026-04-05'),
(105, 5, 'Current', 60000, '2026-05-12');
INSERT INTO Transactions
(account_id, transaction_type, amount)
VALUES
(101, 'Deposit', 5000),
(102, 'Withdrawal', 2000),
(103, 'Deposit', 10000),
(104, 'Withdrawal', 3000),
(105, 'Deposit', 15000);
INSERT INTO Loan
(loan_id, customer_id, loan_type, loan_amount, interest_rate, loan_status)
VALUES
(201, 1, 'Home Loan', 1000000, 8.5, 'Approved'),
(202, 2, 'Personal Loan', 200000, 10.5, 'Approved'),
(203, 3, 'Car Loan', 500000, 9.0, 'Pending'),
(204, 4, 'Education Loan', 300000, 7.5, 'Approved'),
(205, 5, 'Home Loan', 1500000, 8.0, 'Pending');
INSERT INTO Branch
(branch_id, branch_name, branch_city, IFSC_code)
VALUES
(1, 'SBI Main Branch', 'Hyderabad', 'SBIN0001001'),
(2, 'HDFC Branch', 'Guntur', 'HDFC0001002'),
(3, 'ICICI Branch', 'Vijayawada', 'ICIC0001003'),
(4, 'Axis Branch', 'Chennai', 'UTIB0001004'),
(5, 'Canara Branch', 'Bangalore', 'CNRB0001005');
-- Query 1: INSERT
INSERT INTO Customer
(customer_id, customer_name, phone, email, city)
VALUES
(6, 'Suresh', '9876543215', 'suresh@gmail.com', 'Hyderabad');

-- Query 2: UPDATE
UPDATE Account
SET balance = 30000
WHERE account_id = 101;

-- Query 3: DELETE
DELETE FROM Loan
WHERE loan_id = 205;-- Query 1: Display all customers
SELECT * FROM Customer;

-- Query 2: Accounts with balance above 30000
SELECT * FROM Account
WHERE balance > 30000;

-- Query 3: Display accounts in descending balance order
SELECT * FROM Account
ORDER BY balance DESC;
-- Query 1: INNER JOIN
SELECT c.customer_name, a.account_id, a.balance
FROM Customer c
INNER JOIN Account a
ON c.customer_id = a.customer_id;

-- Query 2: LEFT JOIN
SELECT c.customer_name, l.loan_type, l.loan_amount
FROM Customer c
LEFT JOIN Loan l
ON c.customer_id = l.customer_id;

-- Query 3: SUBQUERY
SELECT * FROM Account
WHERE balance > (
    SELECT AVG(balance)
    FROM Account
);
-- Query 1: Create customer view
CREATE VIEW Customer_View AS
SELECT customer_id, customer_name, city
FROM Customer;

-- Query 2: Create account view
CREATE VIEW Account_View AS
SELECT account_id, account_type, balance
FROM Account;

-- Query 3: Display customer view
SELECT * FROM Customer_View;
-- Query 1: Procedure to display customers
DELIMITER //
CREATE PROCEDURE GetCustomers()
BEGIN
    SELECT * FROM Customer;
END //
DELIMITER ;

-- Query 2: Procedure to display accounts
DELIMITER //
CREATE PROCEDURE GetAccounts()
BEGIN
    SELECT * FROM Account;
END //
DELIMITER ;

-- Query 3: Procedure to check balance
DELIMITER //
CREATE PROCEDURE CheckBalance(IN acc_id INT)
BEGIN
    SELECT balance
    FROM Account
    WHERE account_id = acc_id;
END //
DELIMITER ;
-- Query 1: Before inserting customer
DELIMITER //
CREATE TRIGGER Before_Customer_Insert
BEFORE INSERT ON Customer
FOR EACH ROW
BEGIN
    SET NEW.customer_name = UPPER(NEW.customer_name);
END //
DELIMITER ;

-- Query 2: Before inserting account
DELIMITER //
CREATE TRIGGER Before_Account_Insert
BEFORE INSERT ON Account
FOR EACH ROW
BEGIN
    IF NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Negative balance not allowed';
    END IF;
END //
DELIMITER ;

-- Query 3: Before inserting transaction
DELIMITER //
CREATE TRIGGER Before_Transaction_Insert
BEFORE INSERT ON Transactions
FOR EACH ROW
BEGIN
    IF NEW.amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Amount must be positive';
    END IF;
END //
DELIMITER ;
-- Query 1: COMMIT
START TRANSACTION;

UPDATE Account
SET balance = balance + 5000
WHERE account_id = 101;

COMMIT;
-- Query 2: ROLLBACK
START TRANSACTION;

UPDATE Account
SET balance = balance - 2000
WHERE account_id = 101;

ROLLBACK;
-- Query 3: SAVEPOINT
START TRANSACTION;

UPDATE Account
SET balance = balance + 1000
WHERE account_id = 101;

SAVEPOINT sp1;

UPDATE Account
SET balance = balance - 500
WHERE account_id = 102;

ROLLBACK TO sp1;

COMMIT;