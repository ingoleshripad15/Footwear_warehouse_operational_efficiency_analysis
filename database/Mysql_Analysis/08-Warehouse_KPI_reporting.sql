-- Overall project KPI summary --
SELECT 'Customer order records' AS metric,
       CAST(COUNT(*) AS CHAR) AS metric_value,
       'Rows' AS unit
FROM fact_customer_order
UNION ALL
SELECT 'Distinct customer orders',
       CAST(COUNT(DISTINCT order_number) AS CHAR),
       'Orders'
FROM fact_customer_order
UNION ALL
SELECT 'Total ordered units',
       CAST(SUM(quantity_units) AS CHAR),
       'Units'
FROM fact_customer_order
UNION ALL

SELECT 'Picking records',
       CAST(COUNT(*) AS CHAR),
       'Rows'
FROM fact_picking_record
UNION ALL

SELECT 'Distinct picking waves',
       CAST(COUNT(DISTINCT wave_number) AS CHAR),
       'Waves'
FROM fact_picking_record
UNION ALL
SELECT 'Total picking units',
       CAST(SUM(quantity_to_pick) AS CHAR),
       'Units'
FROM fact_picking_record
UNION ALL
SELECT 'Distinct products picked',
       CAST(COUNT(DISTINCT product_key) AS CHAR),
       'Products'
FROM fact_picking_record
UNION ALL

SELECT 'Operators involved in picking',
       CAST(COUNT(DISTINCT operator_key) AS CHAR),
       'Operators'
FROM fact_picking_record
UNION ALL
SELECT 'Distinct picking locations',
       CAST(COUNT(DISTINCT location_code_raw) AS CHAR),
       'Locations'
FROM fact_picking_record;

-- Identifies the products contributing most to picking workload --
SELECT
    location_code_raw,
    COUNT(*) AS picking_records,
    SUM(quantity_to_pick) AS total_picking_units,
    COUNT(DISTINCT wave_number) AS waves_served,
    ROUND(
        SUM(quantity_to_pick) * 100.0 /
        NULLIF(
            (SELECT SUM(quantity_to_pick)
             FROM fact_picking_record), 0
        ),
        2
    ) AS workload_percentage

FROM fact_picking_record
WHERE location_code_raw IS NOT NULL
GROUP BY location_code_raw
ORDER BY total_picking_units DESC
LIMIT 20;

-- Order and picking wave reconciliation --
-- checks wave-level reconciliation between customer orders and picking records --
SELECT
    COUNT(DISTINCT co.wave_number) AS customer_order_waves,

    COUNT(DISTINCT fp.wave_number) AS picking_waves,

    COUNT(DISTINCT CASE
        WHEN fp.wave_number IS NULL
        THEN co.wave_number
    END) AS order_waves_without_picking_records

FROM fact_customer_order co

LEFT JOIN (
    SELECT DISTINCT wave_number
    FROM fact_picking_record
    WHERE wave_number IS NOT NULL
) fp
    ON co.wave_number = fp.wave_number;