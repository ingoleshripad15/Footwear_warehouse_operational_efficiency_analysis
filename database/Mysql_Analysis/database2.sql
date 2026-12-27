SELECT 'stg_customer_order' AS table_name, COUNT(*) AS total_rows
FROM stg_customer_order
UNION ALL
SELECT 'stg_picking_wave', COUNT(*) FROM stg_picking_wave
UNION ALL
SELECT 'stg_product', COUNT(*) FROM stg_product
UNION ALL
SELECT 'stg_storage_location', COUNT(*) FROM stg_storage_location
UNION ALL
SELECT 'stg_random_storage', COUNT(*) FROM stg_random_storage
UNION ALL
SELECT 'stg_dedicated_storage', COUNT(*) FROM stg_dedicated_storage
UNION ALL
SELECT 'stg_class_based_storage', COUNT(*) FROM stg_class_based_storage
UNION ALL
SELECT 'stg_hybrid_storage', COUNT(*) FROM stg_hybrid_storage
UNION ALL
SELECT 'stg_navigation_points', COUNT(*) FROM stg_navigation_points;

DESCRIBE stg_customer_order;
DESCRIBE stg_picking_wave;
DESCRIBE stg_product;
DESCRIBE stg_storage_location;

SELECT
    COUNT(*) AS total_records,

    SUM(codCustomer IS NULL OR TRIM(codCustomer) = '')
        AS missing_customer,

    SUM(Reference IS NULL OR TRIM(Reference) = '')
        AS missing_product,

    SUM(size_us IS NULL OR TRIM(size_us) = '')
        AS missing_size,

    SUM(quantity_units IS NULL OR TRIM(quantity_units) = '')
        AS missing_quantity,

    SUM(creationDate IS NULL OR TRIM(creationDate) = '')
        AS missing_creation_date,

    SUM(operator IS NULL OR TRIM(operator) = '')
        AS missing_operator

FROM stg_customer_order;