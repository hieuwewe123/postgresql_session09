
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    name TEXT,
    total_spent NUMERIC DEFAULT 0
);

CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    total_amount NUMERIC,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

INSERT INTO Customers (name)
SELECT 'Customer ' || gs.n
FROM generate_series(1, 1000) AS gs(n);

INSERT INTO Orders (customer_id, total_amount, order_date)
SELECT
    (random() * 999 + 1)::INTEGER,
    (random() * 990 + 10)::NUMERIC,
    ('2023-01-01'::DATE + (random() * 364)::INTEGER)
FROM generate_series(1, 10000);

UPDATE Customers c
SET total_spent = (
    SELECT COALESCE(SUM(total_amount), 0)
    FROM Orders o
    WHERE o.customer_id = c.customer_id
);

ANALYZE Customers;
ANALYZE Orders;

DROP PROCEDURE IF EXISTS add_order_and_update_customer;

CREATE PROCEDURE add_order_and_update_customer(p_customer_id INT, p_amount NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    customer_exists BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM Customers WHERE customer_id = p_customer_id
    ) INTO customer_exists;

    IF NOT customer_exists THEN
        RAISE EXCEPTION 'Customer ID % does not exist', p_customer_id;
    END IF;

    BEGIN
        INSERT INTO Orders (customer_id, total_amount, order_date)
        VALUES (p_customer_id, p_amount, CURRENT_DATE);

        UPDATE Customers
        SET total_spent = total_spent + p_amount
        WHERE customer_id = p_customer_id;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE EXCEPTION 'Failed to add order: %', SQLERRM;
    END;
END;
$$;

SELECT total_spent FROM Customers WHERE customer_id = 1;
SELECT count(*) FROM Orders WHERE customer_id = 1;

CALL add_order_and_update_customer(1, 500.00);

SELECT total_spent FROM Customers WHERE customer_id = 1;
SELECT count(*) FROM Orders WHERE customer_id = 1;

SELECT total_spent FROM Customers WHERE customer_id = 2;
SELECT count(*) FROM Orders WHERE customer_id = 2;

CALL add_order_and_update_customer(2, 750.00);

SELECT total_spent FROM Customers WHERE customer_id = 2;
SELECT count(*) FROM Orders WHERE customer_id = 2;

CALL add_order_and_update_customer(9999, 1000.00);

 