
CREATE TABLE Sales (
    sale_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    amount DECIMAL(10, 2),
    sale_date DATE
);

INSERT INTO Sales (customer_id, amount, sale_date)
SELECT
    (random() * 999 + 1)::INTEGER,
    (random() * 990 + 10)::DECIMAL(10, 2),
    ('2023-01-01'::DATE + (random() * 364)::INTEGER)
FROM generate_series(1, 100000);

ANALYZE Sales;

DROP PROCEDURE IF EXISTS calculate_total_sales;

CREATE PROCEDURE calculate_total_sales(start_date DATE, end_date DATE, OUT total NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT COALESCE(SUM(amount), 0) INTO total
    FROM Sales
    WHERE sale_date BETWEEN start_date AND end_date;
END;
$$;

CALL calculate_total_sales('2023-01-01', '2023-01-31', NULL);

CALL calculate_total_sales('2023-06-01', '2023-06-30', NULL);

CALL calculate_total_sales('2023-01-01', '2023-12-31', NULL);
 