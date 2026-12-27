-- Phase6 --
-- Create the assumptions table for cost model --
CREATE TABLE IF NOT EXISTS operational_cost_assumptions (
    assumption_id INT AUTO_INCREMENT PRIMARY KEY,
    assumption_name VARCHAR(100) NOT NULL UNIQUE,
    assumption_value DECIMAL(12,3) NOT NULL,
    unit VARCHAR(50),
    description VARCHAR(255)
);

-- Insert the initial assumptions --
INSERT INTO operational_cost_assumptions
(assumption_name, assumption_value, unit, description)
VALUES
('picking_rate', 30, 'units/hour',
 'Illustrative assumed picking rate'),
('hourly_labour_cost', 120, 'INR/hour',
 'Illustrative assumed hourly labour cost'),
('improvement_rate', 10, 'percentage',
 'Illustrative workload reduction scenario')
ON DUPLICATE KEY UPDATE
    assumption_value = VALUES(assumption_value),
    unit = VALUES(unit),
    description = VALUES(description);
    
select * from operational_cost_assumptions;

-- Overall estimated labour requirement --
SELECT
    SUM(quantity_to_pick) AS total_picked_units,

    (SELECT assumption_value
     FROM operational_cost_assumptions
     WHERE assumption_name = 'picking_rate') AS assumed_units_per_hour,

    ROUND(
        SUM(quantity_to_pick) /
        NULLIF(
            (SELECT assumption_value
             FROM operational_cost_assumptions
             WHERE assumption_name = 'picking_rate'),
            0
        ),
        2
    ) AS estimated_labour_hours

FROM fact_picking_record;

-- Overall estimated labour cost --
SELECT
    ROUND(
        SUM(f.quantity_to_pick) / NULLIF(MAX(a.picking_rate), 0),
        2
    ) AS estimated_labour_hours,

    ROUND(
        (SUM(f.quantity_to_pick) / NULLIF(MAX(a.picking_rate), 0))
        * MAX(a.hourly_cost),
        2
    ) AS estimated_labour_cost

FROM fact_picking_record f

CROSS JOIN (
    SELECT
        MAX(CASE
            WHEN assumption_name = 'picking_rate'
            THEN assumption_value
        END) AS picking_rate,

        MAX(CASE
            WHEN assumption_name = 'hourly_labour_cost'
            THEN assumption_value
        END) AS hourly_cost

    FROM operational_cost_assumptions
) a;

-- Estimated workload and cost by operator --
SELECT
    o.operator_name,

    COUNT(f.picking_record_key) AS picking_records,

    SUM(f.quantity_to_pick) AS picked_units,

    ROUND(
        SUM(f.quantity_to_pick) /
        NULLIF(a.picking_rate, 0),
        2
    ) AS estimated_labour_hours,

    ROUND(
        (SUM(f.quantity_to_pick) /
        NULLIF(a.picking_rate, 0))
        * a.hourly_cost,
        2
    ) AS estimated_labour_cost

FROM fact_picking_record f

JOIN dim_operator o
    ON f.operator_key = o.operator_key

CROSS JOIN (
    SELECT
        MAX(CASE
            WHEN assumption_name = 'picking_rate'
            THEN assumption_value
        END) AS picking_rate,

        MAX(CASE
            WHEN assumption_name = 'hourly_labour_cost'
            THEN assumption_value
        END) AS hourly_cost

    FROM operational_cost_assumptions
) a

GROUP BY o.operator_name, a.picking_rate, a.hourly_cost
ORDER BY estimated_labour_cost DESC;


-- Estimate cost by picking wave --
SELECT
    wave_number,

    COUNT(*) AS picking_records,

    SUM(quantity_to_pick) AS total_units,

    ROUND(
        SUM(quantity_to_pick) / 30,
        2
    ) AS estimated_labour_hours,

    ROUND(
        (SUM(quantity_to_pick) / 30) * 120,
        2
    ) AS estimated_labour_cost

FROM fact_picking_record
GROUP BY wave_number
ORDER BY estimated_labour_cost DESC
LIMIT 20;

-- Estimate potential cost savings : 10% improvement rate taken --
SELECT
    ROUND(
        SUM(f.quantity_to_pick) / NULLIF(MAX(a.picking_rate), 0),
        2
    ) AS current_estimated_hours,

    ROUND(
        (SUM(f.quantity_to_pick) / NULLIF(MAX(a.picking_rate), 0))
        * MAX(a.hourly_cost),
        2
    ) AS current_estimated_cost,

    MAX(a.improvement_rate) AS improvement_percentage,

    ROUND(
        (SUM(f.quantity_to_pick) / NULLIF(MAX(a.picking_rate), 0))
        * (MAX(a.improvement_rate) / 100),
        2
    ) AS potential_hours_saved,

    ROUND(
        (SUM(f.quantity_to_pick) / NULLIF(MAX(a.picking_rate), 0))
        * MAX(a.hourly_cost)
        * (MAX(a.improvement_rate) / 100),
        2
    ) AS potential_cost_savings,

    ROUND(
        (SUM(f.quantity_to_pick) / NULLIF(MAX(a.picking_rate), 0))
        * MAX(a.hourly_cost)
        * (1 - MAX(a.improvement_rate) / 100),
        2
    ) AS estimated_cost_after_improvement

FROM fact_picking_record f

CROSS JOIN (
    SELECT
        MAX(CASE
            WHEN assumption_name = 'picking_rate'
            THEN assumption_value
        END) AS picking_rate,

        MAX(CASE
            WHEN assumption_name = 'hourly_labour_cost'
            THEN assumption_value
        END) AS hourly_cost,

        MAX(CASE
            WHEN assumption_name = 'improvement_rate'
            THEN assumption_value
        END) AS improvement_rate

    FROM operational_cost_assumptions
) a;
-- compare 5%, 10%, 15% and 20% improvement scenarios --
WITH baseline AS (
    SELECT
        SUM(quantity_to_pick) /
        (SELECT assumption_value
         FROM operational_cost_assumptions
         WHERE assumption_name = 'picking_rate') AS baseline_hours,

        (SELECT assumption_value
         FROM operational_cost_assumptions
         WHERE assumption_name = 'hourly_labour_cost') AS hourly_cost
    FROM fact_picking_record
),
improvements AS (
    SELECT 5 AS improvement_pct
    UNION ALL SELECT 10
    UNION ALL SELECT 15
    UNION ALL SELECT 20
)
SELECT
    i.improvement_pct,

    ROUND(b.baseline_hours, 2) AS baseline_hours,

    ROUND(
        b.baseline_hours * i.improvement_pct / 100,
        2
    ) AS estimated_hours_saved,

    ROUND(
        b.baseline_hours * b.hourly_cost,
        2
    ) AS baseline_cost,

    ROUND(
        b.baseline_hours * b.hourly_cost
        * i.improvement_pct / 100,
        2
    ) AS potential_cost_savings,

    ROUND(
        b.baseline_hours * b.hourly_cost
        * (1 - i.improvement_pct / 100),
        2
    ) AS estimated_cost_after_improvement

FROM baseline b
CROSS JOIN improvements i
ORDER BY i.improvement_pct;