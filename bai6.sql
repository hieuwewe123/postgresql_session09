
CREATE TABLE Products (
    product_id SERIAL PRIMARY KEY,
    name TEXT,
    price DECIMAL(10, 2),
    category_id INTEGER
);

INSERT INTO Products (name, price, category_id)
SELECT
    'Product ' || gs.n,
    (random() * 990 + 10)::DECIMAL(10, 2),
    (random() * 99 + 1)::INTEGER
FROM generate_series(1, 100000) AS gs(n);

ANALYZE Products;

DROP PROCEDURE IF EXISTS update_product_price;

CREATE PROCEDURE update_product_price(p_category_id INT, p_increase_percent NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
    new_price DECIMAL(10, 2);
BEGIN
    FOR rec IN
        SELECT product_id, price
        FROM Products
        WHERE category_id = p_category_id
    LOOP
        new_price := rec.price * (1 + p_increase_percent / 100);
        UPDATE Products
        SET price = new_price
        WHERE product_id = rec.product_id;
    END LOOP;
END;
$$;

SELECT avg(price) FROM Products WHERE category_id = 1;

CALL update_product_price(1, 10);

SELECT avg(price) FROM Products WHERE category_id = 1;

SELECT avg(price) FROM Products WHERE category_id = 2;

CALL update_product_price(2, 20);

SELECT avg(price) FROM Products WHERE category_id = 2;

