CREATE TABLE fact_customer_order (
    order_line_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL,
    customer_key BIGINT,
    product_key BIGINT,
    operator_key BIGINT,

    order_number BIGINT,
    order_to_collect INT,

    size_us_raw DECIMAL(7,2),
    size_us_normalized DECIMAL(7,2),

    quantity_units INT,
    creation_datetime DATETIME,

    wave_number BIGINT,

    zero_quantity_flag BOOLEAN DEFAULT FALSE,

    INDEX idx_order_number (order_number),
    INDEX idx_order_wave (wave_number),
    INDEX idx_order_datetime (creation_datetime),

    FOREIGN KEY (customer_key)
        REFERENCES dim_customer(customer_key),

    FOREIGN KEY (product_key)
        REFERENCES dim_product(product_key),

    FOREIGN KEY (operator_key)
        REFERENCES dim_operator(operator_key)
);

CREATE TABLE fact_picking_record (
    picking_record_key BIGINT AUTO_INCREMENT PRIMARY KEY,

    source_row_id BIGINT NOT NULL,

    wave_number BIGINT,

    product_key BIGINT,
    operator_key BIGINT,
    location_key BIGINT,

    location_code_raw VARCHAR(100),

    size_us DECIMAL(7,2),

    quantity_to_pick INT,

    INDEX idx_pick_wave (wave_number),
    INDEX idx_pick_operator (operator_key),
    INDEX idx_pick_product (product_key),
    INDEX idx_pick_location (location_key),

    FOREIGN KEY (product_key)
        REFERENCES dim_product(product_key),

    FOREIGN KEY (operator_key)
        REFERENCES dim_operator(operator_key),

    FOREIGN KEY (location_key)
        REFERENCES dim_location(location_key)
);

CREATE TABLE fact_storage_slot (
    storage_slot_key BIGINT AUTO_INCREMENT PRIMARY KEY,

    scenario_name VARCHAR(30) NOT NULL,

    location_key BIGINT,
    location_code VARCHAR(100) NOT NULL,

    classification_code VARCHAR(50),

    slot_number INT,

    product_reference VARCHAR(100),

    quantity DECIMAL(12,3),

    product_key BIGINT,

    FOREIGN KEY (location_key)
        REFERENCES dim_location(location_key),

    FOREIGN KEY (product_key)
        REFERENCES dim_product(product_key),

    INDEX idx_storage_scenario (scenario_name),
    INDEX idx_storage_product (product_reference),
    INDEX idx_storage_location (location_code)
);

-- Assumption Table --
-- Creates a table to document assumptions used in our analysis.--
CREATE TABLE assumptions_register (
    assumption_id BIGINT AUTO_INCREMENT PRIMARY KEY,

    assumption_name VARCHAR(100) NOT NULL,

    assumption_value DECIMAL(14,4),

    unit VARCHAR(50),

    rationale TEXT,

    source_type VARCHAR(50),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- create data-quality issue log --
CREATE TABLE IF NOT EXISTS data_quality_issues (
    issue_id INT AUTO_INCREMENT PRIMARY KEY,
    source_table VARCHAR(100) NOT NULL,
    source_column VARCHAR(100),
    issue_type VARCHAR(100) NOT NULL,
    issue_description TEXT,
    affected_rows INT DEFAULT 0,
    resolution_status VARCHAR(30) DEFAULT 'Open',
    resolution_notes TEXT,
    detected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


  
  
SHOW COLUMNS FROM stg_customer_order;
SHOW COLUMNS FROM stg_picking_wave;
SHOW COLUMNS FROM stg_product;
SHOW COLUMNS FROM stg_storage_location;
SHOW COLUMNS FROM stg_random_storage;
SHOW COLUMNS FROM stg_dedicated_storage;
SHOW COLUMNS FROM stg_class_based_storage;
SHOW COLUMNS FROM stg_hybrid_storage;
SHOW COLUMNS FROM stg_navigation_points;
