-- Phase 3 --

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

select * from stg_customer_order;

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

select
SUM(operator IS not NULL OR TRIM(operator) = '')
        AS missing_operator

FROM stg_customer_order;
-- Check quantity problems - zero , non zero in quantity coolumn --
SELECT
    COUNT(*) AS total_rows,
    SUM(CAST(NULLIF(TRIM(`quantity_units`), '') AS DECIMAL(12,2)) = 0) AS zero_quantity,
    SUM(CAST(NULLIF(TRIM(`quantity_units`), '') AS DECIMAL(12,2)) < 0) AS negative_quantity,
    SUM(TRIM(`quantity_units`) REGEXP '[^0-9.-]') AS non_numeric_quantity
FROM stg_customer_order;

-- Check duplicate-looking customer-order rows and identical values --
SELECT
    codCustomer,
    orderNumber,
    Reference,
    `Size_us`,
    `quantity_units`,
    creationDate,
    waveNumber,
    operator,
    COUNT(*) AS repeated_count
FROM stg_customer_order
GROUP BY
    codCustomer,
    orderNumber,
    Reference,
    `Size_us`,
    `quantity_units`,
    creationDate,
    waveNumber,
    operator
HAVING COUNT(*) > 1
ORDER BY repeated_count DESC
LIMIT 20;

-- Check picking data- to check values --
SELECT
    COUNT(*) AS total_rows,
    SUM(waveNumber IS NULL OR TRIM(waveNumber) = '') AS missing_wave,
    SUM(reference IS NULL OR TRIM(Reference) = '') AS missing_product,
    SUM(locations IS NULL OR TRIM(locations) = '') AS missing_location,
    SUM(operator IS NULL OR TRIM(operator) = '') AS missing_operator,
    SUM(CAST(NULLIF(TRIM(`quantityToPick`), '') AS DECIMAL(12,2)) <= 0) AS invalid_quantity
FROM stg_picking_wave;

-- quantity distribution --
SELECT quantity_units,
count(*) as record_count
from stg_customer_order
group by quantity_units
order by CAST(quantity_units as decimal(12,2));

-- operator workload --
SELECT 
	TRIM(operator) as operator,
    count(*) as picking_records,
    SUM(CAST(quantityToPick AS UNSIGNED)) AS total_units
FROM stg_picking_wave
GROUP BY TRIM(operator)
ORDER BY picking_records DESC;

-- wave distribution --
SELECT 
	waveNumber, count(*) as picking_records,
    sum(CAST(quantitytopick AS unsigned)) as total_units,
    count(distinct Reference) as distinct_product,
    count(distinct locations) as distinct_locations
from stg_picking_wave
group by waveNumber
order by picking_records desc
limit 20;

-- orderNumber + orderToCollect -  test whether it is unique. --

SELECT
    orderNumber,
    orderToCollect,
    COUNT(*) AS occurrences
FROM stg_customer_order
GROUP BY orderNumber, orderToCollect
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;


-- If repeated combinations exist, investigate their product, size and quantity values --
SELECT
    orderNumber,
    orderToCollect,
    Reference,
    size_us,
    quantity_units,
    COUNT(*) AS occurrences
FROM stg_customer_order
GROUP BY
    orderNumber,
    orderToCollect,
    Reference,
    size_us,
    quantity_units
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;


-- Picking wave repeated records --
SELECT
    waveNumber,
    reference,
    size_us,
    quantityToPick,
    locations,
    operator,
    COUNT(*) AS occurrences
FROM stg_picking_wave
GROUP BY
    waveNumber,
    reference,
    size_us,
    quantityToPick,
    locations,
    operator
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 50;

-- Investigate and normalize shoe sizes --
SELECT
    size_us,
    COUNT(*) AS records
FROM stg_customer_order
GROUP BY size_us
ORDER BY CAST(size_us AS DECIMAL(8,2));

SELECT
    size_us,
    COUNT(*) AS records
FROM stg_picking_wave
GROUP BY size_us
ORDER BY CAST(size_us AS DECIMAL(8,2));


-- Investigate unmatched waves and locations  --
-- customer-order wave numbers that do not exist in the picking table.--

SELECT DISTINCT
    c.waveNumber
FROM stg_customer_order c
LEFT JOIN stg_picking_wave p
    ON TRIM(c.waveNumber) = TRIM(p.waveNumber)
WHERE p.waveNumber IS NULL;

-- Check unmapped picking locations --
SELECT
    TRIM(p.locations) AS location_code,
    COUNT(*) AS picking_records
FROM stg_picking_wave p
LEFT JOIN stg_storage_location s
    ON TRIM(p.locations) = TRIM(s.originalLocation)
WHERE s.originalLocation IS NULL
GROUP BY TRIM(p.locations)
ORDER BY picking_records DESC;


-- Final data-quality validation --
-- 1. Product mapping --
SELECT
    COUNT(*) AS total_picking_records,
    SUM(d.product_key IS NULL) AS unmapped_product_records
FROM stg_picking_wave p
LEFT JOIN dim_product d
    ON TRIM(p.reference) = d.product_reference;
    
-- 2. Operator mapping --
SELECT
    COUNT(*) AS total_records,
    SUM(d.operator_key IS NULL) AS unmapped_operators
FROM stg_picking_wave p
LEFT JOIN dim_operator d
    ON TRIM(p.operator) = d.operator_code;
 -- 3. Location mapping --
SELECT
    COUNT(*) AS total_records,
    SUM(d.location_key IS NULL) AS unmapped_locations
FROM stg_picking_wave p
LEFT JOIN dim_location d
    ON TRIM(p.locations) = d.location_code;
    
-- 4. Order quantity reconciliation --
SELECT
    SUM(CAST(quantity_units AS DECIMAL(12,2)))
        AS staging_total_order_units
FROM stg_customer_order;

-- 5. 5 — Picking quantity reconciliation --
SELECT
    SUM(CAST(quantityToPick AS DECIMAL(12,2)))
        AS staging_total_picking_units
FROM stg_picking_wave;

