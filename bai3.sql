
CREATE TABLE Products (
    product_id SERIAL PRIMARY KEY,
    category_id INTEGER NOT NULL,
    price DECIMAL(10, 2),
    stock_quantity INTEGER
);

INSERT INTO Products (category_id, price, stock_quantity)
SELECT
    (random() * 99 + 1)::INTEGER AS category_id, -- 100 danh mục (1-100)
    (random() * 990 + 10)::DECIMAL(10, 2) AS price, -- Giá từ 10.00 đến 1000.00
    (random() * 100)::INTEGER AS stock_quantity -- Tồn kho từ 0 đến 100
FROM generate_series(1, 100000);

ANALYZE Products;

EXPLAIN ANALYZE SELECT * FROM Products WHERE category_id = 1 ORDER BY price;


CREATE INDEX idx_category_id ON Products USING btree (category_id);

CLUSTER Products USING idx_category_id;


ANALYZE Products;
-- Tạo Non-clustered Index trên price
CREATE INDEX idx_price ON Products USING btree (price);


ANALYZE Products;


EXPLAIN ANALYZE SELECT * FROM Products WHERE category_id = 1 ORDER BY price;


SELECT count(*) FROM Products WHERE category_id = 1;

