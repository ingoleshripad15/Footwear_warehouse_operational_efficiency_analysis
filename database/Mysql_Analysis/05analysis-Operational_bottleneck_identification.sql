-- Phase5 --
-- Operational Analysis & Bottleneck Identification --

-- Top 20 products by picking workload and contribution --
WITH product_workload AS (
    SELECT
        p.product_ref,
        COUNT(f.picking_record_key) AS picking_records,
        SUM(f.quantity_to_pick) AS picked_units
    FROM fact_picking_record f
    LEFT JOIN dim_product p
        ON f.product_key = p.product_key
    GROUP BY p.product_ref
),
ranked_products AS (
    SELECT
        product_ref,
        picking_records,
        picked_units,
        ROUND(
            100.0 * picked_units /
            NULLIF(SUM(picked_units) OVER (), 0),
            2
        ) AS workload_share_pct,
        RANK() OVER (ORDER BY picked_units DESC) AS product_rank
    FROM product_workload
)
SELECT *
FROM ranked_products
WHERE product_rank <= 20
ORDER BY product_rank;

-- locations contributing the most picked units --
WITH location_workload AS (
    SELECT
        location_code_raw,
        COUNT(*) AS picking_records,
        SUM(quantity_to_pick) AS picked_units
    FROM fact_picking_record
    GROUP BY location_code_raw
),
ranked_locations AS (
    SELECT
        location_code_raw,
        picking_records,
        picked_units,
        ROUND(
            100.0 * picked_units /
            SUM(picked_units) OVER (), 2
        ) AS workload_share_pct,
        RANK() OVER (ORDER BY picked_units DESC) AS location_rank
    FROM location_workload
)
SELECT *
FROM ranked_locations
ORDER BY location_rank
LIMIT 20;

-- Compare each operator with average workload --
WITH operator_workload AS (
    SELECT
        o.operator_name,
        COUNT(f.picking_record_key) AS picking_records,
        SUM(f.quantity_to_pick) AS picked_units,
        COUNT(DISTINCT f.wave_number) AS waves_handled
    FROM dim_operator o
    LEFT JOIN fact_picking_record f
        ON o.operator_key = f.operator_key
    GROUP BY o.operator_name
),
workload_summary AS (
    SELECT
        *,
        AVG(picked_units) OVER () AS average_units
    FROM operator_workload
)
SELECT
    operator_name,
    picking_records,
    picked_units,
    waves_handled,
    ROUND(average_units, 2) AS average_operator_units,
    ROUND(picked_units - average_units, 2) AS difference_from_average,
    CASE
        WHEN picked_units > average_units * 1.20
            THEN 'Above average workload'
        WHEN picked_units < average_units * 0.80
            THEN 'Below average workload'
        ELSE 'Near average workload'
    END AS workload_category
FROM workload_summary
ORDER BY picked_units DESC;

-- Identifies waves that combine large picking volumes with a wide spread of locations --
SELECT
    wave_number,
    COUNT(*) AS picking_records,
    SUM(quantity_to_pick) AS total_units,
    COUNT(DISTINCT product_key) AS different_products,
    COUNT(DISTINCT location_code_raw) AS different_locations,
    CASE
        WHEN SUM(quantity_to_pick) >= 100
             AND COUNT(DISTINCT location_code_raw) >= 10
            THEN 'High workload and high location diversity'
        WHEN SUM(quantity_to_pick) >= 100
            THEN 'High workload'
        WHEN COUNT(DISTINCT location_code_raw) >= 10
            THEN 'High location diversity'
        ELSE 'Other waves'
    END AS wave_category
FROM fact_picking_record
GROUP BY wave_number
ORDER BY total_units DESC
LIMIT 30;

-- Shows how each product's observed picking demand relates to its storage distribution --
WITH product_demand AS (
    SELECT
        p.product_ref,
        SUM(f.quantity_to_pick) AS total_picked_units,
        COUNT(*) AS picking_records
    FROM fact_picking_record f
    JOIN dim_product p
        ON f.product_key = p.product_key
    GROUP BY p.product_ref
),
storage_distribution AS (
    SELECT
        scenario_name,
        product_reference,
        COUNT(DISTINCT location_code) AS storage_locations,
        SUM(quantity) AS stored_units
    FROM fact_storage_slot
    WHERE product_reference IS NOT NULL
    GROUP BY scenario_name, product_reference
)
SELECT
    s.scenario_name,
    s.product_reference,
    COALESCE(d.total_picked_units, 0) AS total_picked_units,
    COALESCE(d.picking_records, 0) AS picking_records,
    s.storage_locations,
    s.stored_units
FROM storage_distribution s
LEFT JOIN product_demand d
    ON s.product_reference = d.product_ref
ORDER BY
    s.scenario_name,
    total_picked_units DESC;

-- Measures how frequently multiple products share a storage location --
-- identification and picking complexity can be increases --
SELECT
    scenario_name,
    COUNT(*) AS total_occupied_slots,
    COUNT(DISTINCT location_code) AS total_locations,
    SUM(CASE WHEN products_in_location > 1 THEN 1 ELSE 0 END)
        AS locations_with_multiple_products,
    ROUND(
        100.0 * SUM(CASE WHEN products_in_location > 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS multi_product_location_pct
FROM (
    SELECT
        scenario_name,
        location_code,
        COUNT(DISTINCT product_reference) AS products_in_location
    FROM fact_storage_slot
    WHERE product_reference IS NOT NULL
    GROUP BY scenario_name, location_code
) location_summary
GROUP BY scenario_name
ORDER BY multi_product_location_pct;

-- Prioritise products for storage review --
WITH product_demand AS (
    SELECT
        p.product_ref,
        SUM(f.quantity_to_pick) AS total_picked_units
    FROM fact_picking_record f
    JOIN dim_product p
        ON f.product_key = p.product_key
    GROUP BY p.product_ref
),
ranked_demand AS (
    SELECT
        product_ref,
        total_picked_units,
        NTILE(4) OVER (ORDER BY total_picked_units DESC) AS demand_group
    FROM product_demand
),
storage_summary AS (
    SELECT
        scenario_name,
        product_reference,
        COUNT(DISTINCT location_code) AS storage_locations
    FROM fact_storage_slot
    WHERE product_reference IS NOT NULL
    GROUP BY scenario_name, product_reference
)
SELECT
    s.scenario_name,
    d.product_ref,
    d.total_picked_units,
    s.storage_locations,
    CASE
        WHEN d.demand_group = 1 AND s.storage_locations > 1
            THEN 'High demand - review storage placement'
        WHEN d.demand_group = 1
            THEN 'High demand - concentrated storage'
        ELSE 'Other demand group'
    END AS review_category
FROM storage_summary s
JOIN ranked_demand d
    ON s.product_reference = d.product_ref
ORDER BY
    d.demand_group,
    d.total_picked_units DESC;

select * from prep_picking_wave;
select * from fact_picking_record;
show columns from fact_picking_record;