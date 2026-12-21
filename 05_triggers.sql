USE bank_management;

DELIMITER //

-- ==========================================
-- TRIGGER: AUTOMATIC ACCOUNT BALANCE UPDATE
-- ==========================================

CREATE TRIGGER update_balance_after_transaction
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN

    -- Deposit and incoming transfer
    IF NEW.transaction_type IN ('Deposit', 'Transfer In') THEN

        UPDATE Accounts
        SET balance = balance + NEW.amount
        WHERE account_id = NEW.account_id;

    -- Withdrawal and outgoing transfer
    ELSEIF NEW.transaction_type IN ('Withdrawal', 'Transfer Out') THEN

        UPDATE Accounts
        SET balance = balance - NEW.amount
        WHERE account_id = NEW.account_id;

    END IF;

END //

DELIMITER ;