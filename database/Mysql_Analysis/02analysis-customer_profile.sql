-- Profile customer orders --
-- Calculates the number of records and unique business entities in the customer-order table.--
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT orderNumber) AS unique_orders,
    COUNT(DISTINCT codCustomer) AS unique_customers,
    COUNT(DISTINCT Reference) AS unique_products,
    COUNT(DISTINCT waveNumber) AS unique_waves,
    COUNT(DISTINCT operator) AS unique_operators
FROM stg_customer_order;

-- Analyse product demand --
-- Identifies the 20 products with the highest total ordered quantities. --
SELECT
    TRIM(Reference) AS product_reference,
    COUNT(*) AS order_lines,
    SUM(CAST(`quantity_units` AS DECIMAL(12,2))) AS total_ordered_units
FROM stg_customer_order
WHERE Reference IS NOT NULL
GROUP BY TRIM(Reference)
ORDER BY total_ordered_units DESC
LIMIT 20;

-- Analyze demand by shoe size --
SELECT
	trim(Size_us) as shoe_size,
    count(*) as order_lines,
    sum(cast(`quantity_units` as DECIMAL(12,2))) AS total_units
from stg_customer_order
where Size_us is not null
group by Trim(Size_us)
order by total_units DESC;

-- Analyse orders by date --
SELECT
	DATE(STR_TO_DATE(NULLIF(TRIM(creationDate), ''), '%d/%m/%Y %H:%i')) AS order_date,
   -- DATE(STR_TO_DATE(creationDate, '%Y-%m-%d %H:%i')) AS order_date,--
    COUNT(DISTINCT orderNumber) AS total_orders,
    SUM(CAST(`quantity_units` AS DECIMAL(12,2))) AS total_units
FROM stg_customer_order
GROUP BY DATE(STR_TO_DATE(NULLIF(TRIM(creationDate), ''), '%d/%m/%Y %H:%i'))
ORDER BY order_date;

--  Data quality assessment - investigate possible errors --
SELECT
    `quantity_units` AS quantity_value,
    COUNT(*) AS record_count
FROM stg_customer_order
WHERE TRIM(`quantity_units`) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
GROUP BY `quantity_units`;

-- check zero quantities --
SELECT COUNT(*) AS zero_quantity_records
FROM stg_customer_order
WHERE CAST(`quantity_units` AS DECIMAL(12,2)) = 0;

-- Investigate duplicate-looking customer-order rows --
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
LIMIT 30;

-- picking dataset by counting records and unique picking entities --
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT waveNumber) AS unique_waves,
    COUNT(DISTINCT reference) AS unique_products,
    COUNT(DISTINCT locations) AS unique_locations,
    COUNT(DISTINCT operator) AS unique_operators
FROM stg_picking_wave;

-- picking locations missing from the location master --
SELECT
    TRIM(p.locations) AS location_code,
    COUNT(*) AS picking_records
FROM stg_picking_wave p
LEFT JOIN stg_storage_location s
    ON TRIM(p.locations) = TRIM(s.originalLocation)
WHERE s.originalLocation IS NULL
GROUP BY TRIM(p.locations)
ORDER BY picking_records DESC;

-- Compares shoe-size values in customer orders and picking records --
SELECT
    'Customer_Order' AS source_table,
    TRIM(`Size_us`) AS shoe_size,
    COUNT(*) AS records
FROM stg_customer_order
GROUP BY TRIM(`Size_us`)
UNION ALL
SELECT
    'Picking_Wave',
    TRIM(`Size_us`),
    COUNT(*)
FROM stg_picking_wave
GROUP BY TRIM(`Size_us`)
ORDER BY shoe_size;

-- Inspect actual order-date formats --
SELECT
    creationDate,
    COUNT(*) AS records
FROM stg_customer_order
GROUP BY creationDate
ORDER BY creationDate
LIMIT 20;

SELECT
    COUNT(*) AS total_records,
    SUM(
        STR_TO_DATE(creationDate, '%Y-%m-%d %H:%i:%s') IS NULL
        AND creationDate IS NOT NULL
        AND TRIM(creationDate) <> ''
    ) AS unparsed_dates
FROM stg_customer_order;




