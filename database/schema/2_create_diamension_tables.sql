-- Curated database tables --
CREATE TABLE dim_product(
product_key BIGINT AUTO_INCREMENT PRIMARY KEY,
product_reference varchar(100)  NOT Null,
ABC_code varchar(50),
sector varchar(100),

unique key uq_product_reference(product_reference)
);

CREATE TABLE dim_customer (
    customer_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_code VARCHAR(100) NOT NULL,

    UNIQUE KEY uq_customer_code (customer_code)
);

CREATE TABLE dim_operator (
    operator_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    operator_code VARCHAR(100) NOT NULL,

    UNIQUE KEY uq_operator_code (operator_code)
);

CREATE TABLE dim_location (
    location_key BIGINT AUTO_INCREMENT PRIMARY KEY,
    location_code VARCHAR(100) NOT NULL,
    position VARCHAR(100),
    x DECIMAL(12,3),
    y DECIMAL(12,3),
    z DECIMAL(12,3),
    location_status VARCHAR(30),

    UNIQUE KEY uq_location_code (location_code)
);

-- Create the storage scenario master table - to indentify each scenario --
CREATE TABLE IF NOT EXISTS dim_storage_scenario (
    scenario_key INT AUTO_INCREMENT PRIMARY KEY,
    scenario_name VARCHAR(50) NOT NULL UNIQUE,
    scenario_description VARCHAR(255)
);

-- Inserting values in above tables--
INSERT INTO dim_product
(
    product_reference,
    abc_code,
    sector
)
SELECT DISTINCT
    TRIM(product_reference),
    TRIM(ABC_code),
    TRIM(sector)
FROM stg_product
WHERE product_reference IS NOT NULL
  AND TRIM(product_reference) <> '';
  
select * from dim_product;

INSERT INTO dim_customer (customer_code)
SELECT DISTINCT TRIM(codCustomer)
FROM stg_customer_order
WHERE codCustomer IS NOT NULL
  AND TRIM(codCustomer) <> '';
  
INSERT INTO dim_operator (operator_code)
SELECT DISTINCT operator_code
FROM
(
    SELECT TRIM(operator) AS operator_code
    FROM stg_customer_order
    WHERE operator IS NOT NULL
      AND TRIM(operator) <> ''

    UNION

    SELECT TRIM(operator) AS operator_code
    FROM stg_picking_wave
    WHERE operator IS NOT NULL
      AND TRIM(operator) <> ''
) AS operators;

INSERT INTO dim_location
(
    location_code,
    position,
    x,
    y,
    z,
    location_status
)
SELECT DISTINCT
    TRIM(originalLocation),
    TRIM(position),
    CAST(NULLIF(TRIM(x), '') AS DECIMAL(12,3)),
    CAST(NULLIF(TRIM(y), '') AS DECIMAL(12,3)),
    CAST(NULLIF(TRIM(z), '') AS DECIMAL(12,3)),
    'MAPPED'
FROM stg_storage_location
WHERE originalLocation IS NOT NULL
  AND TRIM(originalLocation) <> '';
  
  INSERT IGNORE INTO dim_storage_scenario
(scenario_name, scenario_description)
VALUES
('Random', 'Random storage arrangement'),
('Dedicated', 'Dedicated storage arrangement'),
('Class-Based', 'ABC class-based storage arrangement'),
('Hybrid', 'Hybrid storage arrangement');