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
DROP TABLE IF EXISTS dishes_staging;
CREATE TABLE dishes_staging (
    name TEXT,
    category TEXT,
    price REAL,
    restaurant TEXT
);
SELECT COUNT(*) FROM dishes_staging;
SELECT * FROM dishes_staging LIMIT 1;
DELETE FROM dishes_staging;
--2
SELECT COUNT(*) FROM dishes_staging;
SELECT * FROM dishes_staging;
--3
SELECT
    SUM(name = '') AS name_empty,
    SUM(category = '') AS category_empty,
    SUM(price = '') AS price_empty,
    SUM(restaurant = '') AS restaurant_empty
FROM dishes_staging;
SELECT price, typeof(price)
FROM dishes_staging;
SELECT name, category, price, restaurant, COUNT(*) AS cnt
FROM dishes_staging
GROUP BY name, category, price, restaurant
HAVING COUNT(*) > 1;
SELECT COUNT(*)
FROM (
    SELECT DISTINCT name, category, price, restaurant
    FROM dishes_staging
    WHERE COALESCE(name, '') <> ''
      AND COALESCE(price, '') <> ''
      AND typeof(price) IN ('integer', 'real')
);
--4
CREATE TEMP TABLE import_info AS
SELECT COUNT(*) AS old_count, MAX(id) AS old_max_id
FROM dishes01;
SELECT * FROM import_info;
INSERT INTO dishes01 (name, category, price, restaurant)
SELECT DISTINCT
    name,
    NULLIF(category, ''),
    price,
    NULLIF(restaurant, '')
FROM dishes_staging
WHERE COALESCE(name, '') <> ''
  AND COALESCE(price, '') <> ''
  AND typeof(price) IN ('integer', 'real');
SELECT COUNT(*) FROM dishes01;
SELECT *
FROM dishes01
WHERE id > (SELECT old_max_id FROM import_info);
SELECT *
FROM dishes01
WHERE id > (SELECT old_max_id FROM import_info)
AND (category IS NULL OR restaurant IS NULL);
DROP TABLE dishes_staging;
--5
DROP TABLE import_info;
