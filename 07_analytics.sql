USE bank_management;


-- ==========================================
-- 1. CUSTOMER ACCOUNT SUMMARY
-- ==========================================

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(a.account_id) AS total_accounts,
    COALESCE(SUM(a.balance), 0) AS total_balance
FROM Customers c
LEFT JOIN Accounts a
    ON c.customer_id = a.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_balance DESC;


-- ==========================================
-- 2. OVERALL BANKING PERFORMANCE KPIs
-- ==========================================

WITH
CustomerStats AS (
    SELECT COUNT(*) AS total_customers
    FROM Customers
),
AccountStats AS (
    SELECT
        COUNT(*) AS total_accounts,
        SUM(balance) AS total_deposits_held
    FROM Accounts
),
TransactionStats AS (
    SELECT
        COUNT(*) AS total_transactions,
        SUM(CASE
            WHEN transaction_type = 'Deposit'
            THEN amount ELSE 0
        END) AS total_deposits,
        SUM(CASE
            WHEN transaction_type = 'Withdrawal'
            THEN amount ELSE 0
        END) AS total_withdrawals
    FROM Transactions
),
LoanStats AS (
    SELECT
        SUM(CASE
            WHEN loan_status = 'Approved'
            THEN loan_amount ELSE 0
        END) AS approved_loan_amount,
        SUM(CASE
            WHEN loan_status = 'Pending'
            THEN 1 ELSE 0
        END) AS pending_applications
    FROM Loans
)
SELECT
    cs.total_customers,
    ac.total_accounts,
    ac.total_deposits_held,
    ts.total_transactions,
    ts.total_deposits,
    ts.total_withdrawals,
    ls.approved_loan_amount,
    ls.pending_applications
FROM CustomerStats cs
CROSS JOIN AccountStats ac
CROSS JOIN TransactionStats ts
CROSS JOIN LoanStats ls;


-- ==========================================
-- 3. TOP 5 HIGH-VALUE CUSTOMERS
-- ==========================================

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(a.balance) AS total_balance
FROM Customers c
JOIN Accounts a
    ON c.customer_id = a.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_balance DESC
LIMIT 5;


-- ==========================================
-- 4. LOAN PORTFOLIO ANALYSIS
-- ==========================================

SELECT
    loan_type,
    COUNT(*) AS total_applications,
    SUM(loan_amount) AS total_loan_amount,
    AVG(interest_rate) AS average_interest_rate,

    SUM(CASE
        WHEN loan_status = 'Approved'
        THEN 1 ELSE 0
    END) AS approved_loans,

    SUM(CASE
        WHEN loan_status = 'Pending'
        THEN 1 ELSE 0
    END) AS pending_loans,

    SUM(CASE
        WHEN loan_status = 'Rejected'
        THEN 1 ELSE 0
    END) AS rejected_loans

FROM Loans
GROUP BY loan_type
ORDER BY total_loan_amount DESC;


-- ==========================================
-- 5. TRANSACTION ANALYSIS
-- ==========================================

SELECT
    transaction_type,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount,
    AVG(amount) AS average_transaction
FROM Transactions
GROUP BY transaction_type
ORDER BY total_amount DESC;


-- ==========================================
-- 6. HIGH-VALUE CUSTOMER IDENTIFICATION
-- ==========================================

WITH CustomerBalances AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(a.balance) AS total_balance
    FROM Customers c
    JOIN Accounts a
        ON c.customer_id = a.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)
SELECT *
FROM CustomerBalances
WHERE total_balance > 100000
ORDER BY total_balance DESC;


-- ==========================================
-- 7. CUSTOMER RANKING USING WINDOW FUNCTION
-- ==========================================

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(a.balance) AS total_balance,

    RANK() OVER (
        ORDER BY SUM(a.balance) DESC
    ) AS customer_rank

FROM Customers c
JOIN Accounts a
    ON c.customer_id = a.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name;


-- ==========================================
-- 8. ACCOUNT TRANSACTION RUNNING NET CHANGE
-- ==========================================

SELECT
    transaction_id,
    transaction_type,
    amount,

    CASE
        WHEN transaction_type IN ('Deposit', 'Transfer In')
            THEN amount

        WHEN transaction_type IN ('Withdrawal', 'Transfer Out')
            THEN -amount

        WHEN transaction_type = 'Transfer'
             AND description LIKE 'Transfer to%'
            THEN -amount

        WHEN transaction_type = 'Transfer'
             AND description LIKE 'Transfer from%'
            THEN amount

        ELSE 0
    END AS net_change,

    SUM(
        CASE
            WHEN transaction_type IN ('Deposit', 'Transfer In')
                THEN amount

            WHEN transaction_type IN ('Withdrawal', 'Transfer Out')
                THEN -amount

            WHEN transaction_type = 'Transfer'
                 AND description LIKE 'Transfer to%'
                THEN -amount

            WHEN transaction_type = 'Transfer'
                 AND description LIKE 'Transfer from%'
                THEN amount

            ELSE 0
        END
    ) OVER (
        PARTITION BY account_id
        ORDER BY transaction_date, transaction_id
    ) AS running_net_change

FROM Transactions
WHERE account_id = 1;


-- ==========================================
-- 9. LOAN REPAYMENT SUMMARY
-- ==========================================

SELECT
    l.loan_id,
    l.loan_type,
    l.loan_amount,
    COALESCE(SUM(lp.payment_amount), 0) AS total_paid,
    l.loan_amount - COALESCE(SUM(lp.payment_amount), 0)
        AS outstanding_principal
FROM Loans l
LEFT JOIN Loan_Payments lp
    ON l.loan_id = lp.loan_id
GROUP BY
    l.loan_id,
    l.loan_type,
    l.loan_amount
ORDER BY l.loan_id;