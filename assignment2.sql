/* =========================================
   CSE W02 – Assignment 2: Database
   Author: Bruna Stockett
   File: database/assignment2.sql
   ========================================= */

/* -----------------------------
   8) BUILD DATABASE SCRIPT
   - Creates types/tables
   - Inserts seed data
   ----------------------------- */

/* If you already have these tables, comment out the DROP statements. */
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS classification CASCADE;
DROP TABLE IF EXISTS account CASCADE;

/* (Optional) role/account_type enum; if your starter doesn’t use an enum, skip this. */
-- CREATE TYPE account_type AS ENUM ('Client','Admin');

/* ---- Tables ---- */
CREATE TABLE account (
  account_id        SERIAL PRIMARY KEY,
  account_firstname VARCHAR(50) NOT NULL,
  account_lastname  VARCHAR(50) NOT NULL,
  account_email     VARCHAR(100) UNIQUE NOT NULL,
  account_password  VARCHAR(255) NOT NULL,
  account_type      VARCHAR(20) DEFAULT 'Client' -- or account_type if you created the enum
);

CREATE TABLE classification (
  classification_id   SERIAL PRIMARY KEY,
  classification_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE inventory (
  inv_id          SERIAL PRIMARY KEY,
  inv_make        VARCHAR(50) NOT NULL,
  inv_model       VARCHAR(50) NOT NULL,
  inv_description TEXT NOT NULL,
  inv_image       VARCHAR(255) NOT NULL,
  inv_thumbnail   VARCHAR(255) NOT NULL,
  inv_price       NUMERIC(10,2) NOT NULL,
  inv_year        INTEGER NOT NULL,
  inv_miles       INTEGER NOT NULL,
  inv_color       VARCHAR(30) NOT NULL,
  classification_id INTEGER NOT NULL REFERENCES classification(classification_id)
);

/* ---- Seed data ---- */
INSERT INTO classification (classification_name) VALUES
  ('Sport'), ('SUV'), ('Truck');

INSERT INTO inventory
(inv_make, inv_model, inv_description, inv_image, inv_thumbnail, inv_price, inv_year, inv_miles, inv_color, classification_id)
VALUES
  ('Ford','Raptor','High-performance off-road truck',
   '/images/vehicles/ford-raptor.jpg','/images/vehicles/ford-raptor-tn.jpg', 79999.00, 2023, 12000, 'Blue',
   (SELECT classification_id FROM classification WHERE classification_name='Truck')),
  ('Chevrolet','Tahoe','Full-size SUV with roomy interior',
   '/images/vehicles/chevy-tahoe.jpg','/images/vehicles/chevy-tahoe-tn.jpg', 58950.00, 2022, 18000, 'Black',
   (SELECT classification_id FROM classification WHERE classification_name='SUV')),
  ('Mazda','MX-5','Lightweight roadster with sharp handling',
   '/images/vehicles/mazda-mx5.jpg','/images/vehicles/mazda-mx5-tn.jpg', 31400.00, 2024, 500, 'Red',
   (SELECT classification_id FROM classification WHERE classification_name='Sport'));

/* =========================================
   2) TONY STARK INSERT
   ========================================= */
INSERT INTO account (account_firstname, account_lastname, account_email, account_password, account_type)
VALUES ('Tony','Stark','tony@starkent.com','$2b$10$placeholderHashForTony','Client');

/* =========================================
   3) TONY STARK UPDATE
   ========================================= */
UPDATE account
   SET account_type = 'Admin'
 WHERE account_email = 'tony@starkent.com';

/* =========================================
   4) TONY STARK DELETE
   ========================================= */
DELETE FROM account
 WHERE account_email = 'tony@starkent.com';

/* =========================================
   5) DESCRIPTION UPDATE
   ========================================= */
UPDATE inventory
   SET inv_description = 'A spacious, comfortable interior with modern tech and safety features.'
 WHERE inv_make = 'Chevrolet' AND inv_model = 'Tahoe';

/* =========================================
   6) SELECT WITH JOIN
   ========================================= */
SELECT i.inv_id,
       i.inv_make,
       i.inv_model,
       i.inv_price,
       c.classification_name
  FROM inventory i
  JOIN classification c
    ON i.classification_id = c.classification_id
 ORDER BY c.classification_name, i.inv_make, i.inv_model;

/* =========================================
   7) IMAGE UPDATE (inv_image & inv_thumbnail)
   ========================================= */
-- Ensure inv_image has "/images/vehicles/" prefix if missing.
UPDATE inventory
   SET inv_image =
       CASE
         WHEN inv_image LIKE '/images/vehicles/%' THEN inv_image
         ELSE '/images/vehicles/' || regexp_replace(inv_image, '^/+', '')
       END;

-- Ensure inv_thumbnail matches inv_image but inserts "-tn" before file extension.
UPDATE inventory
   SET inv_thumbnail =
       regexp_replace(inv_image, '\.([^./]+)$', '-tn.\1');
