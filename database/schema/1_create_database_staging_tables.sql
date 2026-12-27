-- Phase 2 --
CREATE DATABASE warehouse_efficiency
character SET utf8mb4
collate utf8mb4_0900_ai_ci;

USE warehouse_efficiency;
select version();

-- staging temperory dataset tables --
CREATE TABLE stg_customer_order(
source_row_id BIGINT auto_increment primary key,
codCustomer varchar(100),
orderNumber varchar(100),
orderToCollect varchar(100),
Reference varchar(100),
Size_us varchar(50),
quantity_units varchar(50),
creationDate varchar(100),
waveNumber varchar(100),
operator varchar(100)
);

select * from stg_customer_order;

SHOW GLOBAL VARIABLES LIKE 'local_infile';
Truncate table stg_customer_order;
Truncate table stg_picking_wave;
Truncate table stg_product;
Truncate table stg_random_storage;
Truncate table stg_class_based_storage;
Truncate table stg_hybrid_storage;
Truncate table stg_navigation_points;
Truncate table stg_dedicated_storage;

select * from stg_customer_order;

CREATE TABLE stg_picking_wave(
source_row_id BIGINT auto_increment primary key,
waveNumber varchar(100),
Reference varchar(100),
size_us varchar(50),
quantityToPick varchar(50),
locations varchar(255),
operator varchar(50)
);

CREATE TABLE stg_product (
    source_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_reference VARCHAR(100),
    ABC_code VARCHAR(50),
    sector VARCHAR(100)
);

CREATE TABLE stg_storage_location (
    source_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    originalLocation VARCHAR(100),
    position VARCHAR(100),
    x VARCHAR(50),
    y VARCHAR(50),
    z VARCHAR(50)
);

CREATE TABLE stg_navigation_points (
    source_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    points_specified VARCHAR(255),
    labels VARCHAR(100)
);

CREATE TABLE stg_random_storage (
    source_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    originalLocation VARCHAR(100),
    slot_1 TEXT, slot_2 TEXT, slot_3 TEXT,
    slot_4 TEXT, slot_5 TEXT, slot_6 TEXT,
    slot_7 TEXT, slot_8 TEXT, slot_9 TEXT,
    slot_10 TEXT, slot_11 TEXT, slot_12 TEXT,
    slot_13 TEXT, slot_14 TEXT, slot_15 TEXT,
    slot_16 TEXT, slot_17 TEXT, slot_18 TEXT
);

CREATE TABLE stg_dedicated_storage (
    source_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    Location VARCHAR(100),
    XYZCOD VARCHAR(50),
    slot_1 TEXT, slot_2 TEXT, slot_3 TEXT,
    slot_4 TEXT, slot_5 TEXT, slot_6 TEXT,
    slot_7 TEXT, slot_8 TEXT, slot_9 TEXT,
    slot_10 TEXT, slot_11 TEXT, slot_12 TEXT,
    slot_13 TEXT, slot_14 TEXT, slot_15 TEXT,
    slot_16 TEXT, slot_17 TEXT, slot_18 TEXT
);

CREATE TABLE stg_class_based_storage (
    source_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    Location VARCHAR(100),
    ABCCOD VARCHAR(50),
    slot_1 TEXT, slot_2 TEXT, slot_3 TEXT,
    slot_4 TEXT, slot_5 TEXT, slot_6 TEXT,
    slot_7 TEXT, slot_8 TEXT, slot_9 TEXT,
    slot_10 TEXT, slot_11 TEXT, slot_12 TEXT,
    slot_13 TEXT, slot_14 TEXT, slot_15 TEXT,
    slot_16 TEXT, slot_17 TEXT, slot_18 TEXT
);

CREATE TABLE stg_hybrid_storage (
    source_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    Location VARCHAR(100),
    XYZCOD VARCHAR(50),
    slot_1 TEXT, slot_2 TEXT, slot_3 TEXT,
    slot_4 TEXT, slot_5 TEXT, slot_6 TEXT,
    slot_7 TEXT, slot_8 TEXT, slot_9 TEXT,
    slot_10 TEXT, slot_11 TEXT, slot_12 TEXT,
    slot_13 TEXT, slot_14 TEXT, slot_15 TEXT,
    slot_16 TEXT, slot_17 TEXT, slot_18 TEXT
);






SELECT
    TABLE_NAME,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME;