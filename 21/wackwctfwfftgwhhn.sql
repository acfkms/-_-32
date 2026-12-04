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
CREATE OR REPLACE FUNCTION price_with_service(p REAL)
RETURNS NUMERIC AS $$
BEGIN
    RETURN ROUND((p * 1.10)::NUMERIC, 2);
END;
$$ LANGUAGE plpgsql IMMUTABLE;
SELECT id, name, price, price_with_service(price) AS price_final
FROM dishes01
ORDER BY id;
--2
CREATE OR REPLACE FUNCTION price_segment(p REAL)
RETURNS TEXT AS $$
BEGIN
    IF p IS NULL THEN
        RETURN 'невідомо';
    ELSIF p < 200 THEN
        RETURN 'бюджетний';
    ELSIF p < 400 THEN
        RETURN 'середній';
    ELSE
        RETURN 'преміум';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;
SELECT id, name, price, price_segment(price) AS segment
FROM dishes01
ORDER BY price;
SELECT price_segment(199.99::REAL);  
SELECT price_segment(200::REAL);     
SELECT price_segment(399.99::REAL);  
SELECT price_segment(400::REAL);     
SELECT price_segment(NULL);          
--3
CREATE OR REPLACE FUNCTION dishes_by_restaurant(r TEXT)
RETURNS TABLE (id INTEGER, name TEXT, category TEXT, price REAL, restaurant TEXT) AS $$
BEGIN
    RETURN QUERY
    SELECT d.id, d.name, d.category, d.price, d.restaurant
    FROM dishes01 d
    WHERE d.restaurant = r;
END;
$$ LANGUAGE plpgsql;
SELECT * FROM dishes_by_restaurant('HONEY');
SELECT * FROM dishes01 WHERE restaurant = 'HONEY';
--4 ERROR:  invalid transaction termination
--CONTEXT:  PL/pgSQL function bad_commit() line 4 at COMMIT
CREATE OR REPLACE FUNCTION bad_commit()
RETURNS VOID AS $$
BEGIN
    INSERT INTO dishes01 (name, price) VALUES ('Помилкова страва', 1);
    COMMIT;
END;
$$ LANGUAGE plpgsql;
--5
-- функ
SELECT id, name, price
FROM dishes01
WHERE price_segment(price) = 'преміум';
--кейс
SELECT id, name, price
FROM dishes01
WHERE CASE
        WHEN price IS NULL THEN 'невідомо'
        WHEN price < 200 THEN 'бюджетний'
        WHEN price < 400 THEN 'середній'
        ELSE 'преміум'
      END = 'преміум';
--6 ERROR:  structure of query does not match function result type
--DETAIL:  Returned type bigint at ordinal position 2, but query expects integer.
DROP FUNCTION IF EXISTS test_types();
CREATE OR REPLACE FUNCTION test_types()
RETURNS TABLE (category VARCHAR) AS $$
BEGIN
    RETURN QUERY SELECT d.category FROM dishes01 d;
END;
$$ LANGUAGE plpgsql;
SELECT * FROM test_types();
DROP FUNCTION IF EXISTS test_avg();
CREATE OR REPLACE FUNCTION test_avg()
RETURNS TABLE (category TEXT, avg_price REAL) AS $$
BEGIN
    RETURN QUERY SELECT d.category, AVG(d.price) FROM dishes01 d GROUP BY d.category;
END;
$$ LANGUAGE plpgsql;
SELECT * FROM test_avg();