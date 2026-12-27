-- Phase7 --
-- Business Recommendations & Decision Support --

-- identifies products that contribute most to the total picking workload --
-- High-demand products --
SELECT
    p.product_ref,
    SUM(f.quantity_to_pick) AS total_picking_units,

    ROUND(
        SUM(f.quantity_to_pick) * 100.0 /
        NULLIF(
            (SELECT SUM(quantity_to_pick)
             FROM fact_picking_record), 0
        ),
        2
    ) AS workload_percentage,

    COUNT(*) AS picking_records,
    COUNT(DISTINCT f.wave_number) AS waves_involved

FROM fact_picking_record f
JOIN dim_product p
    ON f.product_key = p.product_key

GROUP BY p.product_ref
ORDER BY total_picking_units DESC
LIMIT 20;

-- warehouse locations receive the highest picking activity --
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

-- Operator workload distribution --
SELECT
    COALESCE(o.operator_name, 'Unmapped operator') AS operator_name,
    COUNT(*) AS picking_records,
    SUM(f.quantity_to_pick) AS total_picking_units,
    COUNT(DISTINCT f.wave_number) AS waves_handled,
    ROUND(
        SUM(f.quantity_to_pick) * 100.0 /
        NULLIF(
            (SELECT SUM(quantity_to_pick)
             FROM fact_picking_record), 0
        ),
        2
    ) AS workload_percentage

FROM fact_picking_record f

LEFT JOIN dim_operator o
    ON f.operator_key = o.operator_key

GROUP BY o.operator_name
ORDER BY total_picking_units DESC;

-- Compare storage strategies --
SELECT
    scenario_name,
    COUNT(*) AS occupied_slot_records,
    COUNT(DISTINCT location_code) AS total_locations,
    COUNT(DISTINCT product_reference) AS distinct_products,
    SUM(quantity) AS total_stored_quantity,
    ROUND(AVG(quantity), 2) AS average_quantity_per_occupied_slot

FROM fact_storage_slot

WHERE product_reference IS NOT NULL
GROUP BY scenario_name
ORDER BY scenario_name;

-- This combines the demand concentration and storage distribution of products --
WITH product_demand AS (
    SELECT
        p.product_ref,
        SUM(f.quantity_to_pick) AS total_picking_units

    FROM fact_picking_record f
    JOIN dim_product p
        ON f.product_key = p.product_key
    GROUP BY p.product_ref
),

storage_distribution AS (
    SELECT
        scenario_name,
        product_reference,
        COUNT(DISTINCT location_code) AS storage_locations

    FROM fact_storage_slot
    WHERE product_reference IS NOT NULL
    GROUP BY scenario_name, product_reference
)
SELECT
    d.product_ref,
    d.total_picking_units,
    s.scenario_name,
    s.storage_locations,

    CASE
        WHEN d.total_picking_units >= (
            SELECT AVG(total_picking_units)
            FROM product_demand
        )
        AND s.storage_locations > 1
        THEN 'High priority for storage review'

        WHEN d.total_picking_units >= (
            SELECT AVG(total_picking_units)
            FROM product_demand
        )
        THEN 'High demand - review placement'

        WHEN s.storage_locations > 1
        THEN 'Review storage distribution'

        ELSE 'Normal review'
    END AS management_priority

FROM product_demand d

LEFT JOIN storage_distribution s
    ON d.product_ref = s.product_reference

ORDER BY
    d.total_picking_units DESC,
    s.storage_locations DESC;