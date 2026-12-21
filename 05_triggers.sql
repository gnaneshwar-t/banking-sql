USE bank_management;

DELIMITER //

-- ==========================================
-- 1. VALIDATE TRANSACTION BALANCE
-- BEFORE INSERT TRIGGER
-- ==========================================

CREATE TRIGGER validate_transaction_balance
BEFORE INSERT ON Transactions
FOR EACH ROW
BEGIN
    DECLARE v_balance DECIMAL(15,2);

    IF NEW.transaction_type IN ('Withdrawal', 'Transfer Out') THEN

        SELECT balance
        INTO v_balance
        FROM Accounts
        WHERE account_id = NEW.account_id
        FOR UPDATE;

        IF v_balance < NEW.amount THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient account balance';
        END IF;

    END IF;

END //


-- ==========================================
-- 2. AUTOMATIC ACCOUNT BALANCE UPDATE
-- AFTER INSERT TRIGGER
-- ==========================================

CREATE TRIGGER update_balance_after_transaction
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN

    IF NEW.transaction_type IN ('Deposit', 'Transfer In') THEN

        UPDATE Accounts
        SET balance = balance + NEW.amount
        WHERE account_id = NEW.account_id;

    ELSEIF NEW.transaction_type IN ('Withdrawal', 'Transfer Out') THEN

        UPDATE Accounts
        SET balance = balance - NEW.amount
        WHERE account_id = NEW.account_id;

    END IF;

END //

DELIMITER ;
