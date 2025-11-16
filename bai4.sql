
CREATE TABLE Sales (
    sale_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    product_id INTEGER,
    sale_date DATE,
    amount DECIMAL(10, 2)
);

INSERT INTO Sales (customer_id, product_id, sale_date, amount)
SELECT
    (random() * 999 + 1)::INTEGER,
    (random() * 99 + 1)::INTEGER,
    ('2023-01-01'::DATE + (random() * 364)::INTEGER),
    (random() * 990 + 10)::DECIMAL(10, 2)
FROM generate_series(1, 100000);

ANALYZE Sales;

DROP VIEW IF EXISTS CustomerSales;

CREATE VIEW CustomerSales AS
SELECT customer_id, SUM(amount) AS total_amount
FROM Sales
GROUP BY customer_id;

SELECT * FROM CustomerSales WHERE total_amount > 1000;

UPDATE CustomerSales SET total_amount = 1500 WHERE customer_id = 1;

 