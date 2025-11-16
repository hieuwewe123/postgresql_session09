
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    name TEXT,
    email TEXT
);

CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    amount NUMERIC,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

INSERT INTO Customers (name, email)
SELECT
    'Customer ' || gs.n,
    'customer' || gs.n || '@example.com'
FROM generate_series(1, 1000) AS gs(n);

INSERT INTO Orders (customer_id, amount, order_date)
SELECT
    (random() * 999 + 1)::INTEGER,
    (random() * 990 + 10)::NUMERIC,
    ('2023-01-01'::DATE + (random() * 364)::INTEGER)
FROM generate_series(1, 10000);

ANALYZE Customers;
ANALYZE Orders;

DROP PROCEDURE IF EXISTS add_order;

CREATE PROCEDURE add_order(p_customer_id INT, p_amount NUMERIC)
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

    INSERT INTO Orders (customer_id, amount, order_date)
    VALUES (p_customer_id, p_amount, CURRENT_DATE);
END;
$$;

SELECT count(*) FROM Orders WHERE customer_id = 1;

CALL add_order(1, 500.00);

SELECT count(*) FROM Orders WHERE customer_id = 1;

CALL add_order(9999, 1000.00);

SELECT count(*) FROM Orders;

\timing OFF