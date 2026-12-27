-- Shows the actual location, classification and slot columns in each storage scenario --
SHOW COLUMNS FROM stg_random_storage;
SHOW COLUMNS FROM stg_dedicated_storage;
SHOW COLUMNS FROM stg_class_based_storage;
SHOW COLUMNS FROM stg_hybrid_storage;

SELECT *
FROM stg_random_storage
LIMIT 10;

-- Data cleaning and standardization --
-- Creates a preparation table with standardized text values and preserved raw quantity, size and date values --

CREATE TABLE IF NOT EXISTS prep_customer_order AS
SELECT
    NULLIF(TRIM(codCustomer), '') AS customer_id,
    NULLIF(TRIM(orderNumber), '') AS order_number,
    NULLIF(TRIM(orderToCollect), '') AS order_to_collect,
    NULLIF(TRIM(Reference), '') AS product_ref,
    NULLIF(TRIM(`Size_us`), '') AS size_us_raw,
    NULLIF(TRIM(`quantity_units`), '') AS quantity_raw,
    NULLIF(TRIM(creationDate), '') AS creation_date_raw,
    NULLIF(TRIM(waveNumber), '') AS wave_number,
    NULLIF(TRIM(operator), '') AS operator_name
FROM stg_customer_order;

select * from prep_customer_order;
describe prep_customer_order;

select count(*) from stg_customer_order;

SELECT COUNT(*) AS preparation_rows
FROM prep_customer_order;

-- Create standardized picking preparation table --
CREATE TABLE IF NOT EXISTS prep_picking_wave AS
SELECT
    NULLIF(TRIM(waveNumber), '') AS wave_number,
    NULLIF(TRIM(reference), '') AS product_ref,
    NULLIF(TRIM(`Size_us`), '') AS size_us_raw,
    NULLIF(TRIM(`quantityToPick`), '') AS quantity_raw,
    NULLIF(TRIM(locations), '') AS location_code,
    NULLIF(TRIM(operator), '') AS operator_name
FROM stg_picking_wave;

-- product preparation table --
CREATE TABLE IF NOT EXISTS prep_product AS
SELECT
    NULLIF(TRIM(product_reference), '') AS product_ref,
    NULLIF(TRIM(ABC_code), '') AS abc_class,
    NULLIF(TRIM(sector), '') AS sector
FROM stg_product;

-- consolidated storage-slot table --
-- common table where every storage slot can be stored as an individual record --
CREATE TABLE IF NOT EXISTS prep_storage_slot (
    storage_slot_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    scenario_name VARCHAR(50) NOT NULL,
    location_code VARCHAR(100),
    slot_number INT NOT NULL,
    product_ref VARCHAR(100),
    quantity_raw VARCHAR(100),
    raw_slot_value VARCHAR(255)
);

-- Build the curated database - main dimension and fact tables --
-- Create product dimension --
SELECT
    product_ref,
    COUNT(*) AS occurrences
FROM prep_product
WHERE product_ref IS NOT NULL
GROUP BY product_ref
HAVING COUNT(*) > 1;

INSERT INTO dim_product (product_reference, ABC_code, sector)
SELECT
    product_ref,
    abc_class,
    sector
FROM prep_product
WHERE product_ref IS NOT NULL;

select * from dim_product;
select * from dim_operator;
select * from dim_location;

select * from fact_customer_order;
select * from prep_storage_slot;
ALTER TABLE prep_storage_slot
ADD COLUMN source_code VARCHAR(50) NULL;
-- Populate prep_storage_slot --
INSERT INTO prep_storage_slot
(
    scenario_name,
    location_code,
    slot_number,
    product_ref,
    quantity_raw,
    raw_slot_value,
    source_code
)

WITH storage_source AS
(
    SELECT
        'Random' AS scenario_name,
        originalLocation AS location_code,
        NULL AS source_code,
        slot_1, slot_2, slot_3, slot_4, slot_5, slot_6,
        slot_7, slot_8, slot_9, slot_10, slot_11, slot_12,
        slot_13, slot_14, slot_15, slot_16, slot_17, slot_18
    FROM stg_random_storage

    UNION ALL

    SELECT
        'Dedicated',
        Location,
        XYZCOD,
        slot_1, slot_2, slot_3, slot_4, slot_5, slot_6,
        slot_7, slot_8, slot_9, slot_10, slot_11, slot_12,
        slot_13, slot_14, slot_15, slot_16, slot_17, slot_18
    FROM stg_dedicated_storage

    UNION ALL

    SELECT
        'Class-Based',
        Location,
        ABCCOD,
        slot_1, slot_2, slot_3, slot_4, slot_5, slot_6,
        slot_7, slot_8, slot_9, slot_10, slot_11, slot_12,
        slot_13, slot_14, slot_15, slot_16, slot_17, slot_18
    FROM stg_class_based_storage

    UNION ALL

    SELECT
        'Hybrid',
        Location,
        XYZCOD,
        slot_1, slot_2, slot_3, slot_4, slot_5, slot_6,
        slot_7, slot_8, slot_9, slot_10, slot_11, slot_12,
        slot_13, slot_14, slot_15, slot_16, slot_17, slot_18
    FROM stg_hybrid_storage
),

expanded_storage AS
(
    SELECT
        s.scenario_name,
        s.location_code,
        s.source_code,
        j.slot_number,
        NULLIF(TRIM(j.raw_slot_value), '') AS raw_slot_value

    FROM storage_source s

    CROSS JOIN JSON_TABLE
    (
        JSON_ARRAY(
            s.slot_1, s.slot_2, s.slot_3,
            s.slot_4, s.slot_5, s.slot_6,
            s.slot_7, s.slot_8, s.slot_9,
            s.slot_10, s.slot_11, s.slot_12,
            s.slot_13, s.slot_14, s.slot_15,
            s.slot_16, s.slot_17, s.slot_18
        ),
        '$[*]'
        COLUMNS
        (
            slot_number FOR ORDINALITY,
            raw_slot_value VARCHAR(255) PATH '$'
        )
    ) AS j
)

SELECT
    scenario_name,
    TRIM(location_code),
    slot_number,

    CASE
        WHEN raw_slot_value IS NOT NULL
             AND LOCATE(';', raw_slot_value) > 0
        THEN NULLIF(
            TRIM(SUBSTRING_INDEX(raw_slot_value, ';', 1)),
            ''
        )
        ELSE NULL
    END,

    CASE
        WHEN raw_slot_value IS NOT NULL
             AND LOCATE(';', raw_slot_value) > 0
        THEN NULLIF(
            TRIM(SUBSTRING_INDEX(raw_slot_value, ';', -1)),
            ''
        )
        ELSE NULL
    END,

    raw_slot_value,
    source_code

FROM expanded_storage;

Truncate prep_storage_slot;

select * from prep_storage_slot;


-- Reconciliation and quality sign-off --
-- Reconciliation means checking whether the data in the --
-- prepared or curated tables agrees with the source. --
SELECT
    'Customer Order' AS dataset,
    (SELECT COUNT(*) FROM stg_customer_order) AS staging_rows,
    (SELECT COUNT(*) FROM prep_customer_order) AS preparation_rows
UNION ALL

SELECT
    'Picking Wave',
    (SELECT COUNT(*) FROM stg_picking_wave),
    (SELECT COUNT(*) FROM prep_picking_wave);
    
    
-- verify that the product references are unique --    
SELECT
    product_ref,
    COUNT(*) AS occurrences
FROM prep_product
WHERE product_ref IS NOT NULL
GROUP BY product_ref
HAVING COUNT(*) > 1;
   
-- check whether location codes repeat --
SELECT
    TRIM(originalLocation) AS location_code,
    COUNT(*) AS occurrences
FROM stg_storage_location
GROUP BY TRIM(originalLocation)
HAVING COUNT(*) > 1;

 -- Check dimension row counts --   
SELECT 'dim_product' AS table_name, COUNT(*) AS total_rows
FROM dim_product

UNION ALL
SELECT 'dim_customer', COUNT(*) FROM dim_customer

UNION ALL
SELECT 'dim_operator', COUNT(*) FROM dim_operator

UNION ALL
SELECT 'dim_location', COUNT(*) FROM dim_location;

-- Populate/Insert fact tables --
select * from fact_customer_order;
alter table fact_customer_order drop column source_row_id;
SHOW COLUMNS FROM prep_customer_order;
INSERT INTO fact_customer_order
(
    order_number,
    order_to_collect,
    customer_key,
    product_key,
    operator_key,
    wave_number,
    size_us_raw,
    quantity_units,
    creation_datetime
)
SELECT
    po.order_number,
    po.order_to_collect,
    c.customer_key,
    p.product_key,
    o.operator_key,
    po.wave_number,
    po.size_us_raw,

    CASE
        WHEN TRIM(po.quantity_raw) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN CAST(po.quantity_raw AS DECIMAL(12,2))
        ELSE NULL
    END,

    STR_TO_DATE(
        TRIM(po.creation_date_raw),
        '%d/%m/%Y %H:%i'
    )

FROM prep_customer_order po

LEFT JOIN dim_customer c
    ON po.customer_id = c.customer_id

LEFT JOIN dim_product p
    ON po.product_ref = p.product_ref

LEFT JOIN dim_operator o
    ON po.operator_name = o.operator_name;

select * from fact_picking_record;
select * from prep_picking_wave;
alter table fact_picking_record drop column source_row_id;
INSERT INTO fact_picking_record
(
    wave_number,
    product_key,
    operator_key,
    location_key,
    size_us,
    quantity_to_pick,
    location_code_raw
)
SELECT
    pw.wave_number,
    p.product_key,
    o.operator_key,
    l.location_key,
    pw.size_us_raw,

    CASE
        WHEN TRIM(pw.quantity_raw) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN CAST(pw.quantity_raw AS DECIMAL(12,2))
        ELSE NULL
    END,

    pw.location_code

FROM prep_picking_wave pw

LEFT JOIN dim_product p
    ON pw.product_ref = p.product_ref

LEFT JOIN dim_operator o
    ON pw.operator_name = o.operator_name

LEFT JOIN dim_location l
    ON pw.location_code = l.location_code;
    
select * from fact_storage_slot;
select * from prep_storage_slot;
INSERT INTO fact_storage_slot
(
    scenario_name,
    location_key,
    location_code,
    classification_code,
    slot_number,
    product_reference,
    quantity,
    product_key
)
SELECT
    ps.scenario_name,
    l.location_key,
    TRIM(ps.location_code),
    NULL,
    ps.slot_number,
    NULLIF(TRIM(ps.product_ref), ''),

    CASE
        WHEN TRIM(ps.quantity_raw) REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN CAST(ps.quantity_raw AS DECIMAL(12,3))
        ELSE NULL
    END,

    p.product_key

FROM prep_storage_slot ps

LEFT JOIN dim_location l
    ON TRIM(ps.location_code) = TRIM(l.location_code)

LEFT JOIN dim_product p
    ON TRIM(ps.product_ref) = TRIM(p.product_ref);

select * from prep_storage_slot;
select * from fact_storage_slot;
    
select * from prep_customer_order;
alter table dim_customer rename column customer_code to customer_id;
select * from dim_customer; 

INSERT INTO fact_storage_slot
(
    scenario_name,
    location_key,
    location_code,
    classification_code,
    slot_number,
    product_reference,
    quantity,
    product_key
)
SELECT
    ps.scenario_name,
    l.location_key,
    TRIM(ps.location_code),
    NULL,
    ps.slot_number,
    ps.product_ref,

    CASE
        WHEN TRIM(ps.quantity_raw)
             REGEXP '^[0-9]+(\\.[0-9]+)?$'
        THEN CAST(ps.quantity_raw AS DECIMAL(12,3))
        ELSE NULL
    END,

    p.product_key

FROM prep_storage_slot ps

LEFT JOIN dim_location l
    ON TRIM(ps.location_code) = TRIM(l.location_code)

LEFT JOIN dim_product p
    ON TRIM(ps.product_ref) = TRIM(p.product_ref);
    
-- Check fact-table row counts - error = NOTHING IN DATA --
SELECT
    'fact_customer_order' AS table_name,
    COUNT(*) AS total_rows
FROM fact_customer_order

UNION ALL

SELECT
    'fact_picking_record',
    COUNT(*)
FROM fact_picking_record;

select * from fact_storage_slot;

SHOW COLUMNS FROM dim_customer;
SHOW COLUMNS FROM prep_customer_order;

select * from fact_customer_order;
select * from fact_storage_slot;

select * from dim_customer;
select * from dim_product;
select * from dim_operator;
select * from dim_location;
alter table dim_operator Rename column operator_code to operator_name;
select * from fact_storage_slot;

select * from prep_product;
select * from prep_customer_order;

SELECT
    'fact_customer_order_line' AS table_name,
    COUNT(*) AS total_rows
FROM fact_customer_order

UNION ALL

SELECT
    'fact_picking_record',
    COUNT(*)
FROM fact_picking_record;

-- Verify all four scenarios --
SELECT
    scenario_name,
    COUNT(*) AS total_slots,
    COUNT(DISTINCT location_code) AS total_locations,
    COUNT(product_reference) AS occupied_slots,
    COUNT(*) - COUNT(product_reference) AS empty_slots,
    SUM(quantity) AS total_stored_units,
    COUNT(product_key) AS mapped_products,
    COUNT(location_key) AS mapped_locations
FROM fact_storage_slot
GROUP BY scenario_name
ORDER BY scenario_name;

SELECT
    (SELECT COUNT(*) FROM prep_customer_order) AS prepared_order_rows,
    (SELECT COUNT(*) FROM fact_customer_order) AS fact_order_rows,
    (SELECT COUNT(*) FROM prep_picking_wave) AS prepared_picking_rows,
    (SELECT COUNT(*) FROM fact_picking_record) AS fact_picking_rows;
    
SHOW COLUMNS FROM prep_storage_slot;
SHOW COLUMNS FROM fact_storage_slot;
SHOW COLUMNS FROM dim_storage_scenario;

SHOW COLUMNS FROM stg_random_storage;
SHOW COLUMNS FROM stg_dedicated_storage;
SHOW COLUMNS FROM stg_class_based_storage;
SHOW COLUMNS FROM stg_hybrid_storage;