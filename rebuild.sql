/* =========================================
   CSE W02 – Assignment 2: Database Rebuild
   Author: Bruna Stockett
   File: database/rebuild.sql
   ========================================= */

BEGIN;

-- ---------- CLEAN SLATE ----------
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS classification CASCADE;
DROP TABLE IF EXISTS account CASCADE;
DROP TYPE IF EXISTS account_type;

-- ---------- TYPE ----------
CREATE TYPE account_type AS ENUM ('Client','Admin');

-- ---------- TABLES ----------
CREATE TABLE account (
  account_id        SERIAL PRIMARY KEY,
  account_firstname VARCHAR(50) NOT NULL,
  account_lastname  VARCHAR(50) NOT NULL,
  account_email     VARCHAR(100) UNIQUE NOT NULL,
  account_password  VARCHAR(255) NOT NULL,
  account_type      account_type NOT NULL DEFAULT 'Client'
);

CREATE TABLE classification (
  classification_id   SERIAL PRIMARY KEY,
  classification_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE inventory (
  inv_id            SERIAL PRIMARY KEY,
  inv_make          VARCHAR(50) NOT NULL,
  inv_model         VARCHAR(50) NOT NULL,
  inv_description   TEXT NOT NULL,
  inv_image         VARCHAR(255) NOT NULL,
  inv_thumbnail     VARCHAR(255) NOT NULL,
  inv_price         NUMERIC(10,2) NOT NULL,
  inv_year          INTEGER NOT NULL,
  inv_miles         INTEGER NOT NULL,
  inv_color         VARCHAR(30) NOT NULL,
  classification_id INTEGER NOT NULL REFERENCES classification(classification_id)
);

-- ---------- SEED DATA ----------
INSERT INTO classification (classification_name) VALUES
  ('Sport'), ('SUV'), ('Truck');

-- Example starter rows (adjust if your class gave you different data)
INSERT INTO inventory
(inv_make, inv_model, inv_description, inv_image, inv_thumbnail, inv_price, inv_year, inv_miles, inv_color, classification_id)
VALUES
('GM','Hummer','Known for small interiors and off-road presence',
 '/images/gm-hummer.jpg','/images/gm-hummer-tn.jpg', 65000, 2022, 8000, 'Sand',
 (SELECT classification_id FROM classification WHERE classification_name='Truck')),
('Chevrolet','Camaro','Sporty coupe with aggressive styling',
 '/images/camaro.jpg','/images/camaro-tn.jpg', 42000, 2023, 5000, 'Red',
 (SELECT classification_id FROM classification WHERE classification_name='Sport')),
('Mazda','MX-5','Lightweight roadster with sharp handling',
 '/images/mx5.jpg','/images/mx5-tn.jpg', 31000, 2024, 1200, 'Blue',
 (SELECT classification_id FROM classification WHERE classification_name='Sport'));

-- ---------- TASK 1 QUERIES (#4 and #6) ----------
-- 4) Update GM Hummer description using REPLACE
UPDATE inventory
   SET inv_description = REPLACE(inv_description, 'small interiors', 'a huge interior')
 WHERE inv_id = (
   SELECT inv_id FROM inventory
    WHERE inv_make = 'GM' AND inv_model = 'Hummer'
    LIMIT 1
 );

-- 6) Add "/vehicles" into both image paths
UPDATE inventory
   SET inv_image     = REPLACE(inv_image,     '/images/', '/images/vehicles/'),
       inv_thumbnail = REPLACE(inv_thumbnail, '/images/', '/images/vehicles/');

COMMIT;

-- ---------- VERIFICATION QUERIES (Optional for demo) ----------
-- SELECT inv_make, inv_model, inv_description FROM inventory WHERE inv_make='GM' AND inv_model='Hummer';
-- SELECT inv_make, inv_model, c.classification_name
-- FROM inventory i JOIN classification c USING (classification_id)
-- WHERE c.classification_name='Sport';
-- SELECT inv_image, inv_thumbnail FROM inventory;
