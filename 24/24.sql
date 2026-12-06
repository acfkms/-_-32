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
CREATE TABLE orders_log (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER,
    action TEXT,
    old_status TEXT,
    new_status TEXT,
    logged_at TIMESTAMP DEFAULT now()
);
--2
CREATE OR REPLACE FUNCTION log_order_change() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO orders_log (order_id, action, old_status, new_status)
        VALUES (NEW.id, 'INSERT', NULL, NEW.status);
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.status IS DISTINCT FROM NEW.status THEN
            INSERT INTO orders_log (order_id, action, old_status, new_status)
            VALUES (NEW.id, 'UPDATE', OLD.status, NEW.status);
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_log_order
AFTER INSERT OR UPDATE ON orders01
FOR EACH ROW
EXECUTE FUNCTION log_order_change();
INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
VALUES (2, 4, CURRENT_DATE, 'вул. Тестова, 10', 'прийнято');
UPDATE orders01 SET status = 'в дорозі'
WHERE id = (SELECT MAX(id) FROM orders01);
SELECT * FROM orders_log ORDER BY id;
--3
CREATE OR REPLACE FUNCTION check_order_rules() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status IS NOT NULL
       AND NEW.status NOT IN ('прийнято', 'в дорозі', 'доставлено', 'скасовано') THEN
        RAISE EXCEPTION 'Недопустимий статус замовлення: "%" (допустимі: прийнято, в дорозі, доставлено, скасовано)',
            NEW.status;
    END IF;
    IF TG_OP = 'UPDATE'
       AND OLD.status IN ('доставлено', 'скасовано')
       AND NEW.status IN ('прийнято', 'в дорозі') THEN
        RAISE EXCEPTION 'Завершене замовлення % не можна відновити: % -> %',
            OLD.id, OLD.status, NEW.status;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_check_order
BEFORE INSERT OR UPDATE ON orders01
FOR EACH ROW
EXECUTE FUNCTION check_order_rules();
--4 ERROR:  Недопустимий статус замовлення: "відправлено" (допустимі: прийнято, в дорозі, доставлено, скасовано)
--CONTEXT:  PL/pgSQL function check_order_rules() line 5 at RAISE
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;         
-- а)
INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
VALUES (2, 4, CURRENT_DATE, 'вул. Тестова, 11', 'відправлено');
SELECT COUNT(*) AS cnt, MAX(id) AS max_id FROM orders01;          
SELECT * FROM orders01 WHERE address = 'вул. Тестова, 11';        
-- б)
UPDATE orders01 SET status = 'в дорозі' WHERE id = 1;
--5
SELECT COUNT(*) AS log_before FROM orders_log;
-- 1)
INSERT INTO orders01 (dish_id, courier_id, order_date, address, status)
VALUES (3, 5, CURRENT_DATE, 'вул. Підвальна, 7', 'прийнято');
-- 2)
UPDATE orders01 SET status = 'доставлено'
WHERE id = (SELECT MAX(id) FROM orders01);
-- 3) 
UPDATE orders01 SET status = 'в дорозі'
WHERE id = (SELECT MAX(id) FROM orders01);
SELECT COUNT(*) AS log_after FROM orders_log;                 
SELECT * FROM orders_log ORDER BY id DESC LIMIT 3;
SELECT id, status FROM orders01 ORDER BY id DESC LIMIT 1;         