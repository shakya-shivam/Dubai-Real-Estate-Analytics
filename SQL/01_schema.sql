-- ============================================================================
-- Dubai Real Estate Analytics - Star Schema DDL (PostgreSQL)
-- Defines normalized dimension tables, central fact table with referential
-- integrity constraints, and indexes for optimized Power BI querying.
-- ============================================================================

-- 1. Dimension Tables (Create first to establish primary keys)
CREATE TABLE dim_date (
    date_key    INT PRIMARY KEY,
    full_date   DATE NOT NULL,
    year        SMALLINT NOT NULL,
    quarter     SMALLINT NOT NULL,
    month_num   SMALLINT NOT NULL,
    month_name  VARCHAR(10) NOT NULL,
    year_month  VARCHAR(7) NOT NULL
);

CREATE TABLE dim_area (
    area_id       INT PRIMARY KEY,
    area_name_en  VARCHAR(150) NOT NULL
);

CREATE TABLE dim_project (
    project_number     BIGINT PRIMARY KEY,
    project_name_en    VARCHAR(255) NOT NULL,
    master_project_en  VARCHAR(255) NOT NULL
);

CREATE TABLE dim_property (
    property_key          INT PRIMARY KEY,
    property_type_en      VARCHAR(100) NOT NULL,
    property_sub_type_en  VARCHAR(150) NOT NULL,
    property_usage_en     VARCHAR(100) NOT NULL,
    rooms_en              VARCHAR(50) NOT NULL,
    has_parking           SMALLINT NOT NULL
);

CREATE TABLE dim_trans_type (
    trans_type_key     INT PRIMARY KEY,
    trans_group_en     VARCHAR(50) NOT NULL,
    procedure_name_en  VARCHAR(150) NOT NULL,
    reg_type_en        VARCHAR(100) NOT NULL
);

-- 2. Fact Table (With Foreign Key constraints)
CREATE TABLE fact_transactions (
    transaction_id        VARCHAR(50) PRIMARY KEY,
    date_key              INT NOT NULL REFERENCES dim_date(date_key),
    area_id               INT NOT NULL REFERENCES dim_area(area_id),
    project_number        BIGINT NOT NULL REFERENCES dim_project(project_number),
    property_key          INT NOT NULL REFERENCES dim_property(property_key),
    trans_type_key        INT NOT NULL REFERENCES dim_trans_type(trans_type_key),
    nearest_metro_en      VARCHAR(150),
    nearest_mall_en       VARCHAR(150),
    nearest_landmark_en   VARCHAR(150),
    procedure_area        NUMERIC(14, 2) NOT NULL,
    actual_worth          NUMERIC(18, 2) NOT NULL,
    meter_sale_price      NUMERIC(14, 2),
    no_of_parties_role_1  SMALLINT DEFAULT 0,
    no_of_parties_role_2  SMALLINT DEFAULT 0,
    no_of_parties_role_3  SMALLINT DEFAULT 0
);

-- 3. Performance Indexes (Optimizes Power BI filtering and joins)
CREATE INDEX idx_fact_date ON fact_transactions(date_key);
CREATE INDEX idx_fact_area ON fact_transactions(area_id);
CREATE INDEX idx_fact_trans_type ON fact_transactions(trans_type_key);