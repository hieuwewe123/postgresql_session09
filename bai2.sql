
DROP TABLE IF EXISTS Users;


CREATE TABLE Users (
    user_id SERIAL PRIMARY KEY,
    email TEXT NOT NULL,
    username TEXT
);

INSERT INTO Users (email, username)
SELECT
    'user' || gs.n || '@example.com' AS email,
    'user' || gs.n AS username
FROM generate_series(1, 100000) AS gs(n);


INSERT INTO Users (email, username) VALUES ('example@example.com', 'example_user');

ALTER TABLE Users ADD CONSTRAINT unique_email UNIQUE (email);

ANALYZE Users;

EXPLAIN ANALYZE SELECT * FROM Users WHERE email = 'example@example.com';


CREATE INDEX idx_email_hash ON Users USING hash (email);


ANALYZE Users;


EXPLAIN ANALYZE SELECT * FROM Users WHERE email = 'example@example.com';


SELECT count(*) FROM Users WHERE email = 'example@example.com';

