# Bank Management System Using MySQL

## Project Overview

A relational database project built using MySQL 8.0 to manage core banking operations, including customer management, account handling, financial transactions, loan processing, and banking analytics.

The project demonstrates practical SQL concepts through database design, stored procedures, triggers, constraints, views, indexing, and analytical queries.

## Technologies Used

- MySQL 8.0
- MySQL Shell
- SQL

## Database Architecture

The database consists of five main tables:

| Table | Description |
|---|---|
| Customers | Stores customer information |
| Accounts | Maintains customer bank accounts and balances |
| Transactions | Records deposits, withdrawals, and transfers |
| Loans | Stores loan applications and approval status |
| Loan_Payments | Tracks loan repayment records |

## Key Features

### 1. Customer Management
- Customer registration
- Customer information management
- Unique email and phone number validation

### 2. Account Management
- Savings and current account management
- Multiple accounts per customer
- Account balance tracking

### 3. Transaction Management
- Money deposits
- Cash withdrawals
- Transfers between accounts
- Automatic balance updates using triggers
- Transaction history

### 4. Loan Management
- Loan application processing
- Loan approval and rejection
- Loan repayment tracking
- Outstanding principal calculation

### 5. Banking Analytics
- Overall banking performance KPIs
- Customer account summaries
- Top five high-value customers
- Loan portfolio analysis
- Transaction analysis
- Customer ranking using window functions
- Running transaction net changes

## SQL Concepts Demonstrated

- DDL and DML operations
- Primary and foreign keys
- UNIQUE and CHECK constraints
- INNER JOIN and LEFT JOIN
- Aggregate functions: SUM, COUNT, AVG
- GROUP BY and HAVING
- Subqueries and CTEs
- Window functions: RANK() and SUM() OVER()
- Stored procedures
- Triggers
- Views
- Indexing and EXPLAIN
- Transactions using START TRANSACTION, COMMIT and ROLLBACK
- Error handling using SQL handlers

## Project Structure

```text
Bank-Management-System/
│
├── 01_database.sql
├── 02_table_creation.sql
├── 03_sample_data.sql
├── 04_stored_procedures.sql
├── 05_triggers.sql
├── 06_views_and_indexes.sql
├── 07_analytics.sql
└── README.md
```

## Setup Instructions

### Prerequisites

- MySQL Server 8.0 or later
- MySQL Shell or MySQL command-line client

### Step 1: Create the database

Execute:

```sql
SOURCE 01_database.sql;
```

### Step 2: Create tables

```sql
SOURCE 02_table_creation.sql;
```

### Step 3: Insert sample data

```sql
SOURCE 03_sample_data.sql;
```

### Step 4: Create stored procedures

```sql
SOURCE 04_stored_procedures.sql;
```

### Step 5: Create triggers

```sql
SOURCE 05_triggers.sql;
```

### Step 6: Create views and verify indexes

```sql
SOURCE 06_views_and_indexes.sql;
```

### Step 7: Execute analytics

```sql
SOURCE 07_analytics.sql;
```

## Example Stored Procedure Calls

```sql
-- Deposit money
CALL deposit_money(1, 5000);

-- Withdraw money
CALL withdraw_money(1, 1000);

-- Transfer money
CALL transfer_money(1, 2, 2000);

-- Apply for a loan
CALL apply_for_loan(9, 'Personal Loan', 500000, 10.5);

-- Update loan status
CALL update_loan_status(7, 'Approved');

-- Repay a loan
CALL repay_loan(7, 20000);
```

## Learning Outcomes

- Designed a relational database for banking operations.
- Implemented transactional financial operations.
- Automated account balance updates using triggers.
- Developed reusable stored procedures with error handling.
- Applied indexing to improve query performance.
- Used advanced SQL analytics to derive business insights.

## Future Improvements

- Implement a more comprehensive transaction ledger with opening-balance reconciliation.
- Add EMI and interest amortization calculations.
- Introduce role-based access control.
- Add audit logging and stronger transaction validation.
- Extend customer segmentation and banking analytics.

## Disclaimer

This is an educational SQL project using synthetic banking data. It is not intended for real banking transactions or production deployment.