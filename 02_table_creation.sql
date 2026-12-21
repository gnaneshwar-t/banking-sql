USE bank_management;

-- 1. Customers
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(10),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(200),
    city VARCHAR(50),
    registration_date DATE DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;


-- 2. Accounts
CREATE TABLE Accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(15,2) DEFAULT 0.00,
    opening_date DATE DEFAULT (CURRENT_DATE),

    CONSTRAINT fk_accounts_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id),

    CONSTRAINT chk_account_balance
        CHECK (balance >= 0),

    CONSTRAINT chk_account_type
        CHECK (account_type IN ('Savings', 'Current')),

    INDEX idx_accounts_customer (customer_id)
) ENGINE=InnoDB;


-- 3. Transactions
CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    description VARCHAR(200),

    CONSTRAINT fk_transactions_account
        FOREIGN KEY (account_id)
        REFERENCES Accounts(account_id),

    CONSTRAINT chk_transaction_amount
        CHECK (amount > 0),

    CONSTRAINT chk_transaction_type
        CHECK (
            transaction_type IN (
                'Deposit',
                'Withdrawal',
                'Transfer',
                'Transfer In',
                'Transfer Out'
            )
        ),

    INDEX idx_transactions_account_date
        (account_id, transaction_date)
) ENGINE=InnoDB;


-- 4. Loans
CREATE TABLE Loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    loan_type VARCHAR(30) NOT NULL,
    loan_amount DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    loan_status VARCHAR(20) DEFAULT 'Pending',
    application_date DATE DEFAULT (CURRENT_DATE),

    CONSTRAINT fk_loans_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id),

    CONSTRAINT chk_loan_amount
        CHECK (loan_amount > 0),

    CONSTRAINT chk_interest_rate
        CHECK (interest_rate > 0),

    CONSTRAINT chk_loan_status
        CHECK (loan_status IN ('Pending', 'Approved', 'Rejected')),

    INDEX idx_loans_customer_status
        (customer_id, loan_status)
) ENGINE=InnoDB;


-- 5. Loan Payments
CREATE TABLE Loan_Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    payment_amount DECIMAL(15,2) NOT NULL,
    payment_date DATE DEFAULT (CURRENT_DATE),

    CONSTRAINT fk_loan_payments_loan
        FOREIGN KEY (loan_id)
        REFERENCES Loans(loan_id),

    CONSTRAINT chk_payment_amount
        CHECK (payment_amount > 0),

    INDEX idx_loan_payments_loan (loan_id)
) ENGINE=InnoDB;