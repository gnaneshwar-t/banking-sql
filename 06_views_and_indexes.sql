USE bank_management;

-- ==========================================
-- 1. CUSTOMER ACCOUNT VIEW
-- ==========================================

CREATE VIEW Customer_Account_View AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city,
    a.account_number,
    a.account_type,
    a.balance
FROM Customers c
JOIN Accounts a
    ON c.customer_id = a.customer_id;


-- ==========================================
-- 2. LOAN SUMMARY VIEW
-- ==========================================

CREATE VIEW Loan_Summary_View AS
SELECT
    l.loan_id,
    c.first_name,
    c.last_name,
    l.loan_type,
    l.loan_amount,
    l.interest_rate,
    l.loan_status
FROM Loans l
JOIN Customers c
    ON l.customer_id = c.customer_id;


-- ==========================================
-- 3. INDEX VERIFICATION
-- ==========================================

SHOW INDEX FROM Accounts;

SHOW INDEX FROM Transactions;

SHOW INDEX FROM Loans;