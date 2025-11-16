
CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE,
    total_amount DECIMAL(10, 2)
);

INSERT INTO Orders (customer_id, order_date, total_amount)
SELECT
    (random() * 999 + 1)::INTEGER AS customer_id,
    ('2023-01-01'::DATE + (random() * 364)::INTEGER) AS order_date,
    (random() * 990 + 10)::DECIMAL(10, 2) AS total_amount
FROM generate_series(1, 100000);

ANALYZE Orders;

EXPLAIN ANALYZE SELECT * FROM Orders WHERE customer_id = 1;

CREATE INDEX idx_customer_id ON Orders USING btree (customer_id);

ANALYZE Orders;


EXPLAIN ANALYZE SELECT * FROM Orders WHERE customer_id = 1;


SELECT count(*) FROM Orders WHERE customer_id = 1;

