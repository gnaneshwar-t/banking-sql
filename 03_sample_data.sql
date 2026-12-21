USE bank_management;

-- ==========================================
-- 1. CUSTOMER DATA
-- ==========================================

INSERT INTO Customers
(customer_id, first_name, last_name, date_of_birth, gender, email, phone, address, city)
VALUES
(1, 'Rahul', 'Sharma', '1995-04-12', 'Male', 'rahul@gmail.com', '9876543210', 'Banjara Hills', 'Hyderabad'),
(2, 'Priya', 'Reddy', '1997-08-21', 'Female', 'priya@gmail.com', '9876543211', 'Madhapur', 'Hyderabad'),
(3, 'Arjun', 'Kumar', '1994-02-15', 'Male', 'arjun@gmail.com', '9876543212', 'Whitefield', 'Bangalore'),
(4, 'Sneha', 'Patel', '1996-11-10', 'Female', 'sneha@gmail.com', '9876543213', 'Andheri', 'Mumbai'),
(5, 'Vikram', 'Singh', '1992-06-25', 'Male', 'vikram@gmail.com', '9876543214', 'Connaught Place', 'Delhi'),
(6, 'Ananya', 'Rao', '1998-03-18', 'Female', 'ananya@gmail.com', '9876543215', 'Gachibowli', 'Hyderabad'),
(7, 'Karthik', 'Verma', '1995-09-09', 'Male', 'karthik@gmail.com', '9876543216', 'T Nagar', 'Chennai'),
(8, 'Meera', 'Nair', '1997-12-05', 'Female', 'meera@gmail.com', '9876543217', 'Kochi', 'Kochi'),
(9, 'Rohit', 'Mehta', '1998-06-15', 'Male', 'rohit@gmail.com', '9876543218', 'Madhapur', 'Hyderabad');


-- ==========================================
-- 2. ACCOUNT DATA
-- ==========================================

INSERT INTO Accounts
(account_id, customer_id, account_number, account_type, balance)
VALUES
(1, 1, 'ICICI100001', 'Savings', 38000),
(2, 1, 'ICICI100002', 'Current', 112000),
(3, 2, 'ICICI100003', 'Savings', 63000),
(4, 3, 'ICICI100004', 'Savings', 22000),
(5, 4, 'ICICI100005', 'Current', 105000),
(6, 5, 'ICICI100006', 'Savings', 125000),
(7, 6, 'ICICI100007', 'Savings', 47000),
(8, 7, 'ICICI100008', 'Current', 68000),
(9, 8, 'ICICI100009', 'Savings', 69000),
(10, 9, 'ICICI100010', 'Savings', 10000);


-- ==========================================
-- 3. LOAN DATA
-- ==========================================

INSERT INTO Loans
(loan_id, customer_id, loan_type, loan_amount, interest_rate, loan_status)
VALUES
(1, 1, 'Home Loan', 2500000, 8.5, 'Approved'),
(2, 2, 'Personal Loan', 300000, 11.5, 'Approved'),
(3, 3, 'Car Loan', 800000, 9.0, 'Pending'),
(4, 4, 'Education Loan', 500000, 7.5, 'Approved'),
(5, 5, 'Home Loan', 3500000, 8.2, 'Rejected'),
(6, 6, 'Personal Loan', 200000, 12.0, 'Pending'),
(7, 9, 'Personal Loan', 500000, 10.5, 'Approved');


-- ==========================================
-- 4. LOAN PAYMENT DATA
-- ==========================================

INSERT INTO Loan_Payments
(payment_id, loan_id, payment_amount)
VALUES
(1, 1, 25000),
(2, 1, 25000),
(3, 2, 10000),
(4, 2, 10000),
(5, 4, 15000),
(6, 7, 20000);

-- Sample transaction history
INSERT INTO Transactions
(account_id, transaction_type, amount, description)
VALUES
(1, 'Deposit', 10000, 'Salary credited'),
(1, 'Withdrawal', 5000, 'ATM withdrawal'),
(2, 'Deposit', 20000, 'Business income'),
(3, 'Deposit', 15000, 'Cash deposit'),
(3, 'Withdrawal', 3000, 'Shopping'),
(4, 'Deposit', 8000, 'Salary credited'),
(5, 'Withdrawal', 10000, 'Bill payment'),
(6, 'Deposit', 25000, 'Savings deposit'),
(7, 'Withdrawal', 2000, 'ATM withdrawal'),
(8, 'Deposit', 12000, 'Business payment'),
(9, 'Withdrawal', 4000, 'Online payment'),
(1, 'Transfer Out', 5000, 'Transfer to account 2'),
(2, 'Transfer In', 5000, 'Transfer from account 1');
