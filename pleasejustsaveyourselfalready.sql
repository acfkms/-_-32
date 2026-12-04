DROP TABLE IF EXISTS orders01;
DROP TABLE IF EXISTS couriers01;
DROP TABLE IF EXISTS dishes01;

CREATE TABLE dishes01 (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT,
    price REAL NOT NULL,
    restaurant TEXT
);

CREATE TABLE couriers01 (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    transport TEXT
);

CREATE TABLE orders01 (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dish_id INTEGER NOT NULL,
    courier_id INTEGER NOT NULL,
    order_date TEXT NOT NULL,
    address TEXT NOT NULL,
    status TEXT,
    FOREIGN KEY (dish_id) REFERENCES dishes01(id),
    FOREIGN KEY (courier_id) REFERENCES couriers01(id)
);

--1 без цього прийшлося би весь час писати селект фром. а так воно виконуватиметься одращу по всійч таблиці
CREATE VIEW active_orders AS
SELECT id, dish_id, courier_id, order_date, address, status
FROM orders01
WHERE status = 'в дорозі';
SELECT * FROM active_orders;
--2
--SELECT COUNT(*) FROM active_orders; -- ДО
INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
VALUES (4, 3, '2024-12-04', 'вул. Володимирська, 15', 'в дорозі');
SELECT COUNT(*) FROM active_orders;   -- ПІСЛЯ
SELECT * FROM active_orders;
--3
INSERT INTO active_orders (dish_id, courier_id, order_date, address)
VALUES (2, 4, '2024-12-04', 'вул. Саксаганського, 3');
SELECT * FROM orders01 ORDER BY id DESC LIMIT 3;
--4 подання зловвило новий рядок тільки після рефреш а не інсерт
CREATE MATERIALIZED VIEW active_orders_mat AS
SELECT id, dish_id, courier_id, order_date, address, status
FROM orders01
WHERE status = 'в дорозі';
SELECT COUNT(*) FROM active_orders;      -- звичайне n
SELECT COUNT(*) FROM active_orders_mat;  -- матеріалізоване n
INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
VALUES (6, 6, '2024-12-04', 'вул. Богдана Хмельницького, 8', 'в дорозі');
SELECT COUNT(*) FROM active_orders;      -- n+1 (одразу)
SELECT COUNT(*) FROM active_orders_mat;  -- n (старе)
REFRESH MATERIALIZED VIEW active_orders_mat;
SELECT COUNT(*) FROM active_orders_mat;  -- n+1 (тепер)
--5
CREATE OR REPLACE VIEW active_orders AS
SELECT id, dish_id, courier_id, order_date, address, status
FROM orders01
WHERE status IN ('в дорозі', 'готується');
SELECT * FROM active_orders;
--6 ERROR:  cannot insert into view "orders_details"
--DETAIL:  Views that do not select from a single table or view are not automatically updatable.
CREATE VIEW orders_details AS
SELECT o.id AS order_id, d.name AS dish_name, c.last_name AS courier_last_name, o.status
FROM orders01 o
JOIN dishes01 d ON d.id = o.dish_id
JOIN couriers01 c ON c.id = o.courier_id;
INSERT INTO orders_details (dish_name, courier_last_name, status)
VALUES ('Біф мелт', 'Мельник', 'в дорозі');
--теж 6 ERROR:  new row violates check option for view "active_orders"
--DETAIL:  Failing row contains (..., скасовано).
CREATE OR REPLACE VIEW active_orders AS
SELECT id, dish_id, courier_id, order_date, address, status
FROM orders01
WHERE status = 'в дорозі'
WITH CHECK OPTION;
--або так
INSERT INTO active_orders (dish_id, courier_id, order_date, address, status)
VALUES (1, 2, '2024-12-04', 'вул. Рейтарська, 4', 'в дорозі');
--або так
INSERT INTO active_orders (dish_id, courier_id, order_date, address, status)
VALUES (1, 2, '2024-12-04', 'вул. Рейтарська, 5', 'скасовано');