USE bank_management;

DELIMITER //


-- ==========================================
-- 1. DEPOSIT MONEY
-- ==========================================

CREATE PROCEDURE deposit_money(
    IN p_account_id INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN
    DECLARE account_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Deposit amount must be positive';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO account_exists
    FROM Accounts
    WHERE account_id = p_account_id;

    IF account_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account does not exist';
    END IF;

    INSERT INTO Transactions
    (account_id, transaction_type, amount, description)
    VALUES
    (p_account_id, 'Deposit', p_amount, 'Cash deposit');

    COMMIT;
END //


-- ==========================================
-- 2. WITHDRAW MONEY
-- ==========================================

CREATE PROCEDURE withdraw_money(
    IN p_account_id INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_balance DECIMAL(15,2);
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Withdrawal amount must be positive';
    END IF;

    START TRANSACTION;

    SELECT balance INTO v_balance
    FROM Accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF v_found = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account does not exist';
    END IF;

    IF v_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    INSERT INTO Transactions
    (account_id, transaction_type, amount, description)
    VALUES
    (p_account_id, 'Withdrawal', p_amount, 'Cash withdrawal');

    COMMIT;
END //


-- ==========================================
-- 3. TRANSFER MONEY
-- ==========================================

CREATE PROCEDURE transfer_money(
    IN p_from_account INT,
    IN p_to_account INT,
    IN p_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_from_balance DECIMAL(15,2);
    DECLARE v_to_balance DECIMAL(15,2);
    DECLARE v_missing BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_missing = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer amount must be positive';
    END IF;

    IF p_from_account = p_to_account THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Accounts must be different';
    END IF;

    START TRANSACTION;

    IF p_from_account < p_to_account THEN

        SELECT balance INTO v_from_balance
        FROM Accounts
        WHERE account_id = p_from_account
        FOR UPDATE;

        SELECT balance INTO v_to_balance
        FROM Accounts
        WHERE account_id = p_to_account
        FOR UPDATE;

    ELSE

        SELECT balance INTO v_to_balance
        FROM Accounts
        WHERE account_id = p_to_account
        FOR UPDATE;

        SELECT balance INTO v_from_balance
        FROM Accounts
        WHERE account_id = p_from_account
        FOR UPDATE;

    END IF;

    IF v_missing THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'One or both accounts do not exist';
    END IF;

    IF v_from_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient balance';
    END IF;

    INSERT INTO Transactions
    (account_id, transaction_type, amount, description)
    VALUES
    (
        p_from_account,
        'Transfer Out',
        p_amount,
        CONCAT('Transfer to account ', p_to_account)
    ),
    (
        p_to_account,
        'Transfer In',
        p_amount,
        CONCAT('Transfer from account ', p_from_account)
    );

    COMMIT;
END //


-- ==========================================
-- 4. APPLY FOR LOAN
-- ==========================================

CREATE PROCEDURE apply_for_loan(
    IN p_customer_id INT,
    IN p_loan_type VARCHAR(30),
    IN p_loan_amount DECIMAL(15,2),
    IN p_interest_rate DECIMAL(5,2)
)
BEGIN
    DECLARE v_customer_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_loan_amount <= 0 OR p_interest_rate <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loan amount and interest rate must be positive';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_customer_count
    FROM Customers
    WHERE customer_id = p_customer_id;

    IF v_customer_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;

    INSERT INTO Loans (
        customer_id,
        loan_type,
        loan_amount,
        interest_rate,
        loan_status
    )
    VALUES (
        p_customer_id,
        p_loan_type,
        p_loan_amount,
        p_interest_rate,
        'Pending'
    );

    COMMIT;
END //


-- ==========================================
-- 5. UPDATE LOAN STATUS
-- ==========================================

CREATE PROCEDURE update_loan_status(
    IN p_loan_id INT,
    IN p_status VARCHAR(20)
)
BEGIN
    DECLARE v_current_status VARCHAR(20);
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_status NOT IN ('Approved', 'Rejected') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid loan status';
    END IF;

    START TRANSACTION;

    SELECT loan_status INTO v_current_status
    FROM Loans
    WHERE loan_id = p_loan_id
    FOR UPDATE;

    IF v_found = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loan application does not exist';
    END IF;

    IF v_current_status <> 'Pending' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only pending applications can be reviewed';
    END IF;

    UPDATE Loans
    SET loan_status = p_status
    WHERE loan_id = p_loan_id;

    COMMIT;
END //


-- ==========================================
-- 6. REPAY LOAN
-- ==========================================

CREATE PROCEDURE repay_loan(
    IN p_loan_id INT,
    IN p_payment_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_loan_amount DECIMAL(15,2);
    DECLARE v_total_paid DECIMAL(15,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_payment_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount must be positive';
    END IF;

    START TRANSACTION;

    SELECT loan_amount, loan_status
    INTO v_loan_amount, v_status
    FROM Loans
    WHERE loan_id = p_loan_id
    FOR UPDATE;

    IF v_found = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loan does not exist';
    END IF;

    IF v_status <> 'Approved' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only approved loans can receive payments';
    END IF;

    SELECT COALESCE(SUM(payment_amount), 0)
    INTO v_total_paid
    FROM Loan_Payments
    WHERE loan_id = p_loan_id;

    IF p_payment_amount > (v_loan_amount - v_total_paid) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment exceeds outstanding loan amount';
    END IF;

    INSERT INTO Loan_Payments
    (loan_id, payment_amount)
    VALUES
    (p_loan_id, p_payment_amount);

    COMMIT;
END //

DELIMITER ;