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
--1
CREATE PROCEDURE register_order(p_dish_id INTEGER, p_courier_id INTEGER, p_address TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
    VALUES (p_dish_id, p_courier_id, CURRENT_DATE, p_address, 'в дорозі');

    UPDATE couriers01
    SET transport = 'Пішки'
    WHERE id = p_courier_id AND transport IS NULL;
END;
$$;
SELECT id, last_name, transport FROM couriers01 WHERE id = 1;
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;
CALL register_order(2, 1, 'вул. Гончара, 9');
SELECT id, last_name, transport FROM couriers01 WHERE id = 1;  
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;        
SELECT * FROM orders01 ORDER BY id DESC LIMIT 1;  
--2 ERROR:  register_order(integer, integer, unknown) is a procedure
--HINT:  To call a procedure, use CALL.
SELECT register_order(2, 1, 'вул. Гончара, 10');
--ERROR:  procedure register_order(integer, integer) does not exist
--HINT:  No procedure matches the given name and argument types. You might need to add explicit type casts.
CALL register_order(2, 1);
--3
CREATE OR REPLACE PROCEDURE register_order(p_dish_id INTEGER, p_courier_id INTEGER, p_address TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_dish_id IS NULL OR p_courier_id IS NULL THEN
        RAISE EXCEPTION 'Страва і кур''єр обов''язкові (страва %, кур''єр %)', p_dish_id, p_courier_id;
    END IF;
    IF p_address IS NULL OR trim(p_address) = '' THEN
        RAISE EXCEPTION 'Адреса доставки не може бути порожньою (страва %, кур''єр %)', p_dish_id, p_courier_id;
    END IF;
    INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
    VALUES (p_dish_id, p_courier_id, CURRENT_DATE, p_address, 'в дорозі');
    UPDATE couriers01
    SET transport = 'Пішки'
    WHERE id = p_courier_id AND transport IS NULL;
END;
$$;
--успішненький
CALL register_order(4, 3, 'вул. Ярославів Вал, 12');
--помилковенький
UPDATE couriers01 SET transport = NULL WHERE id = 1;
SELECT COUNT(*) FROM orders01;                       
SELECT id, transport FROM couriers01 WHERE id = 1;   
CALL register_order(2, 1, '');
SELECT * FROM orders01 ORDER BY id DESC LIMIT 1;
--ERROR:  Адреса доставки не може бути порожньою (страва 2, кур'єр 1)
--CONTEXT:  PL/pgSQL function register_order(integer,integer,text) line 8 at RAISE
--4
CREATE PROCEDURE register_order_ret(
    p_dish_id INTEGER,
    p_courier_id INTEGER,
    p_address TEXT,
    OUT p_order_id INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
    VALUES (p_dish_id, p_courier_id, CURRENT_DATE, p_address, 'в дорозі')
    RETURNING id INTO p_order_id
    UPDATE couriers01
    SET transport = 'Пішки'
    WHERE id = p_courier_id AND transport IS NULL;
END;
$$
CALL register_order_ret(6, 5, 'вул. Басейна, 3', NULL);   
SELECT MAX(id) FROM orders01;    
SELECT proname, prokind, pg_get_function_arguments(oid) AS args
FROM pg_proc
WHERE proname IN ('register_order', 'register_order_ret');