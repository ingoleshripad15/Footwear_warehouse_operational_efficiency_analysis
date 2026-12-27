-- Phase 4- Business Analysis--
-- Overall warehouse KPIs --

-- Overall warehouse KPIs - overall scale of warehouse --
SELECT
    (SELECT COUNT(*) FROM fact_customer_order) AS order_lines,
    (SELECT COUNT(DISTINCT order_number)
     FROM fact_customer_order) AS unique_orders,
    (SELECT COUNT(DISTINCT customer_key)
     FROM fact_customer_order) AS unique_customers,
    (SELECT SUM(quantity_units)
     FROM fact_customer_order) AS ordered_units,
    (SELECT COUNT(DISTINCT wave_number)
     FROM fact_picking_record) AS picking_waves,
    (SELECT COUNT(*)
     FROM fact_picking_record) AS picking_records,
    (SELECT SUM(quantity_to_pick)
     FROM fact_picking_record) AS picked_units;
     
-- Top 15 products by customer demand --
SELECT
    p.product_ref,
    p.ABC_code,
    p.sector,
    SUM(f.quantity_units) AS total_ordered_units,
    COUNT(DISTINCT f.order_number) AS total_orders
FROM fact_customer_order f
JOIN dim_product p
    ON f.product_key = p.product_key
GROUP BY
    p.product_ref,
    p.ABC_code,
    p.sector
ORDER BY total_ordered_units DESC
LIMIT 15;

-- Picking workload by operator --
SELECT
    o.operator_name,
    COUNT(f.picking_record_key) AS picking_records,
    SUM(f.quantity_to_pick) AS total_picked_units,
    COUNT(DISTINCT f.wave_number) AS waves_handled,
    COUNT(DISTINCT f.product_key) AS different_products
FROM dim_operator o
LEFT JOIN fact_picking_record f
    ON o.operator_key = f.operator_key
GROUP BY o.operator_name
ORDER BY total_picked_units DESC;

-- Identify workload-heavy waves --
SELECT
    wave_number,
    COUNT(*) AS picking_records,
    SUM(quantity_to_pick) AS total_units,
    COUNT(DISTINCT product_key) AS different_products,
    COUNT(DISTINCT location_key) AS mapped_locations,
    COUNT(DISTINCT operator_key) AS operators
FROM fact_picking_record
GROUP BY wave_number
ORDER BY total_units DESC
LIMIT 20;

-- Most frequently used picking locations --
SELECT
    f.location_code_raw,
    l.location_code,
    COUNT(*) AS picking_records,
    SUM(f.quantity_to_pick) AS picked_units
FROM fact_picking_record f
LEFT JOIN dim_location l
    ON f.location_key = l.location_key
GROUP BY
    f.location_code_raw,
    l.location_code
ORDER BY picking_records DESC
LIMIT 20;

-- Picking workload by ABC category --
SELECT
    p.ABC_code,
    COUNT(DISTINCT p.product_ref) AS different_products,
    COUNT(f.picking_record_key) AS picking_records,
    SUM(f.quantity_to_pick) AS total_picked_units
FROM fact_picking_record f
JOIN dim_product p
    ON f.product_key = p.product_key
GROUP BY p.ABC_code
ORDER BY total_picked_units DESC;

SHOW COLUMNS FROM fact_storage_slot;
SHOW COLUMNS FROM dim_storage_scenario;

-- Overall comparison of all four strategies --
SELECT
    scenario_name,
    COUNT(DISTINCT location_code) AS total_locations,
    COUNT(DISTINCT CONCAT(location_code, '-', slot_number)) AS occupied_slots,
    COUNT(DISTINCT product_reference) AS distinct_products,
    SUM(quantity) AS total_stored_units,
    ROUND(AVG(quantity), 2) AS avg_units_per_occupied_slot,
    ROUND(
        COUNT(DISTINCT CONCAT(location_code, '-', slot_number))
        / COUNT(DISTINCT location_code),
        2
    ) AS avg_occupied_slots_per_location
FROM fact_storage_slot
GROUP BY scenario_name
ORDER BY total_stored_units DESC;

-- Storage classification comparison --
SELECT
    scenario_name,
    classification_code,
    COUNT(DISTINCT location_code) AS locations_used,
    COUNT(*) AS occupied_slot_records,
    COUNT(DISTINCT product_reference) AS distinct_products,
    SUM(quantity) AS total_units
FROM fact_storage_slot
GROUP BY
    scenario_name,
    classification_code
ORDER BY
    scenario_name,
    total_units DESC;

SELECT *
FROM fact_storage_slot
LIMIT 10;

select * from dim_location;
select * from fact_picking_record;