DROP TABLE IF EXISTS orders01;
DROP TABLE IF EXISTS couriers01;
DROP TABLE IF EXISTS dishes01;

PRAGMA foreign_keys = ON;

CREATE TABLE dishes01 (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT,
    price REAL NOT NULL,
    restaurant TEXT
);

INSERT INTO dishes01 (id, name, category, price, restaurant) VALUES
(1, 'Панкейки з нутелою', 'випічка', 330, 'pancake cafe'),
(2, 'Салат крабовий', 'українська кухня', 140, 'чілміл'),
(3, 'Котлети з м’яса індика', 'корисна їжа', 246, 'Mama Tato'),
(4, 'Біф мелт', 'сніданок', 501, 'HONEY'),
(5, 'Круасан з лососем', 'сніданок', 402, 'HONEY'),
(6, 'Локшина з креветками', 'азійська кухня', 369, 'chin chin'),
(7, 'Англійський сніданок', 'італійська кухня', 289, 'паштет'),
(8, 'THIS IS БІГ БІФ БУРГЕР', 'американська кухня', 625, 'THIS IS ПИВБАР');

CREATE TABLE couriers01 (
    id INTEGER PRIMARY KEY,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    transport TEXT
);

INSERT INTO couriers01 (id, last_name, first_name, phone, transport) VALUES
(1, 'Карпачов', 'Дмитро', '0998991391', NULL),
(2, 'Костенко', 'Ліна', '0958928938', 'Велосипед'),
(3, 'Мельник', 'Антон', '0671236941', 'Мотоцикл'),
(4, 'Іванчук', 'Петро', '09901040011', 'Велосипед'),
(5, 'Шевченко', 'Тарас', '0662206199', 'Велосипед'),
(6, 'Петренко', 'Іван', '0981103799', 'Мотоцикл');

CREATE TABLE orders01 (
    id INTEGER PRIMARY KEY,
    dish_id INTEGER NOT NULL,
    courier_id INTEGER NOT NULL,
    order_date TEXT NOT NULL,
    address TEXT NOT NULL,
    status TEXT,
    FOREIGN KEY (dish_id) REFERENCES dishes01(id),
    FOREIGN KEY (courier_id) REFERENCES couriers01(id)
);
INSERT INTO orders01 (id, dish_id, courier_id, order_date, address, status) VALUES
(1, 1, 2, '2024-03-01', 'вул. Хрещатик, 1', 'доставлено'),
(2, 3, 3, '2021-03-02', 'вул. Шевченка, 10', 'в дорозі'),
(3, 5, 5, '2014-03-03', 'вул. Лесі Українки, 5', 'доставлено'),
(4, 8, 6, '2011-03-04', 'вул. Сагайдачного, 22', 'скасовано'),
(5, 2, 4, '2001-03-05', 'вул. Франка, 7', 'доставлено');
--1
PRAGMA foreign_keys = ON;
EXPLAIN QUERY PLAN
SELECT * FROM orders01
WHERE courier_id = 2;
--2
CREATE INDEX idx_orders_courier
ON orders01(courier_id);
EXPLAIN QUERY PLAN
SELECT * FROM orders01
WHERE courier_id = 2;
EXPLAIN QUERY PLAN
SELECT * FROM orders01 INDEXED BY idx_orders_courier
WHERE courier_id = 2;
--3
EXPLAIN QUERY PLAN
SELECT * FROM orders01 INDEXED BY idx_orders_courier
WHERE courier_id = 2 AND status = 'доставлено';
CREATE INDEX idx_orders_courier_status
ON orders01(courier_id, status);
EXPLAIN QUERY PLAN
SELECT * FROM orders01 INDEXED BY idx_orders_courier_status
WHERE courier_id = 2 AND status = 'доставлено';
--4
EXPLAIN QUERY PLAN
SELECT id, order_date
FROM orders01 NOT INDEXED
ORDER BY order_date;
CREATE INDEX idx_orders_date
ON orders01(order_date);
EXPLAIN QUERY PLAN
SELECT id, order_date
FROM orders01 INDEXED BY idx_orders_date
ORDER BY order_date;
--5
DROP INDEX idx_orders_courier;
EXPLAIN QUERY PLAN
SELECT * FROM orders01
WHERE courier_id = 2;
SELECT name
FROM sqlite_master
WHERE type = 'index'
AND tbl_name = 'orders01';