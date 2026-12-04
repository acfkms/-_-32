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
SELECT c.id, c.last_name
FROM couriers01 c
WHERE NOT EXISTS (SELECT 1 FROM orders01 o
                  WHERE o.courier_id = c.id AND o.status IN ('прийнято', 'в дорозі'))
ORDER BY c.id;
--1
CREATE PROCEDURE place_order(p_dish_id INTEGER, p_courier_id INTEGER, p_address TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_name  TEXT;
    v_price REAL;
BEGIN
    IF p_dish_id IS NULL OR p_courier_id IS NULL THEN
        RAISE EXCEPTION 'Страва і кур''єр обов''язкові (страва %, кур''єр %)', p_dish_id, p_courier_id;
    END IF;
    IF p_address IS NULL OR trim(p_address) = '' THEN
        RAISE EXCEPTION 'Адреса доставки не може бути порожньою (страва %)', p_dish_id;
    END IF;
    SELECT name, price INTO v_name, v_price
    FROM dishes01
    WHERE id = p_dish_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Страви з id % не існує', p_dish_id;
    END IF;
    IF EXISTS (SELECT 1 FROM orders01
               WHERE courier_id = p_courier_id
                 AND status IN ('прийнято', 'в дорозі')) THEN
        RAISE EXCEPTION 'Кур''єр % уже має незавершене замовлення', p_courier_id;
    END IF;
    INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
    VALUES (p_dish_id, p_courier_id, CURRENT_DATE, p_address, 'прийнято');
    RAISE NOTICE 'Замовлення прийнято: "%", ціна %, кур''єр %', v_name, v_price, p_courier_id;
END;
$$;
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;
-- 1)
CALL place_order(4, 2, 'вул. Липська, 3');
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;
-- 2)
CALL place_order(99, 4, 'вул. Липська, 4');
-- ERROR
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;
-- 3) 
CALL place_order(5, 2, 'вул. Липська, 5');
-- ERROR
--2
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;   
--ERROR:  insert or update on table "orders01" violates foreign key constraint "orders01_courier_id_fkey"
--DETAIL:  Key (courier_id)=(999) is not present in table "couriers01".
CREATE OR REPLACE PROCEDURE place_order(p_dish_id INTEGER, p_courier_id INTEGER, p_address TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_name  TEXT;
    v_price REAL;
BEGIN
    IF p_dish_id IS NULL OR p_courier_id IS NULL THEN
        RAISE EXCEPTION 'Страва і кур''єр обов''язкові (страва %, кур''єр %)', p_dish_id, p_courier_id;
    END IF;
    IF p_address IS NULL OR trim(p_address) = '' THEN
        RAISE EXCEPTION 'Адреса доставки не може бути порожньою (страва %)', p_dish_id;
    END IF;
    SELECT name, price INTO v_name, v_price
    FROM dishes01
    WHERE id = p_dish_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Страви з id % не існує', p_dish_id;
    END IF;
    IF EXISTS (SELECT 1 FROM orders01
               WHERE courier_id = p_courier_id
                 AND status IN ('прийнято', 'в дорозі')) THEN
        RAISE EXCEPTION 'Кур''єр % уже має незавершене замовлення', p_courier_id;
    END IF;
    BEGIN
        INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
        VALUES (p_dish_id, p_courier_id, CURRENT_DATE, p_address, 'прийнято');
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Кур''єра з id % не існує', p_courier_id;
    END;
    RAISE NOTICE 'Замовлення прийнято: "%", ціна %, кур''єр %', v_name, v_price, p_courier_id;
END;
$$;
CALL place_order(1, 999, 'вул. Тестова, 1');
-- ERROR
SELECT COUNT(*), MAX(id) FROM orders01; 
--3
CREATE OR REPLACE PROCEDURE reprice_dishes(p_percent NUMERIC, p_max NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    r     RECORD;
    v_new NUMERIC;
BEGIN
    FOR r IN SELECT id, price FROM dishes01 ORDER BY id LOOP
        v_new := round(r.price::NUMERIC * (1 + p_percent / 100), 2);
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Ціна страви % перевищила б межу: %', r.id, v_new;
        END IF;
        UPDATE dishes01 SET price = v_new WHERE id = r.id;
        COMMIT;
    END LOOP;
END;
$$;
SELECT id, name, price FROM dishes01 ORDER BY id;  --дддддоо
CALL reprice_dishes(10, 400);
SELECT id, name, price FROM dishes01 ORDER BY id;   -- ПІСЛЯ
--4 ERROR:  invalid transaction termination
--CONTEXT:  PL/pgSQL function reprice_dishes(numeric,numeric) line 12 at COMMIT
BEGIN;
CALL reprice_dishes(10, 100000);
ROLLBACK;
SELECT id, name, price FROM dishes01 ORDER BY id;
    BEGIN
        INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
        VALUES (p_dish_id, p_courier_id, CURRENT_DATE, p_address, 'прийнято');
        COMMIT;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Кур''єра з id % не існує', p_courier_id;
    END;
CALL place_order(4, <вільний_id>, 'вул. Прорізна, 2');
--ERROR:  cannot commit while a subtransaction is active
--5
UPDATE dishes01
SET price = CASE id WHEN 1 THEN 330 WHEN 2 THEN 140 WHEN 3 THEN 246 END
WHERE id IN (1, 2, 3);
CREATE OR REPLACE PROCEDURE reprice_dishes(p_percent NUMERIC, p_max NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    r     RECORD;
    v_new NUMERIC;
BEGIN
    FOR r IN SELECT id, price FROM dishes01 ORDER BY id LOOP
        v_new := round(r.price::NUMERIC * (1 + p_percent / 100), 2);
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Ціна страви % перевищила б межу: %', r.id, v_new;
        END IF;
        UPDATE dishes01 SET price = v_new WHERE id = r.id;
    END LOOP;
END;
$$;

SELECT id, name, price FROM dishes01 ORDER BY id;   -- до
CALL reprice_dishes(10, 400);                      
SELECT id, name, price FROM dishes01 ORDER BY id;   -- після
