
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: create_dimensions.sql
Schema: warehouse

Purpose:
Create the four dimension tables for the H&M analytical warehouse.

Tables:
1. dim_customer
2. dim_article
3. dim_date
4. dim_sales_channel

Design:
- Surrogate keys identify warehouse dimension records.
- Source identifiers are retained as unique business keys.
- Descriptive attributes are stored in dimension tables.
===============================================================================
*/


-- ============================================================================
-- 0. Create warehouse schema
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS warehouse;


-- ============================================================================
-- 1. Customer Dimension
-- ============================================================================

CREATE TABLE warehouse.dim_customer (
    customer_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id VARCHAR(64) NOT NULL UNIQUE,

    fn SMALLINT,
    active SMALLINT,
    club_member_status VARCHAR(30),
    fashion_news_frequency VARCHAR(30),
    age SMALLINT,
    postal_code VARCHAR(64)
);


-- ============================================================================
-- 2. Article Dimension
-- ============================================================================

CREATE TABLE warehouse.dim_article (
    article_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    article_id VARCHAR(20) NOT NULL UNIQUE,

    product_code VARCHAR(20),
    prod_name VARCHAR(255),
    product_type_no INTEGER,
    product_type_name VARCHAR(100),
    product_group_name VARCHAR(100),

    graphical_appearance_no INTEGER,
    graphical_appearance_name VARCHAR(100),

    colour_group_code INTEGER,
    colour_group_name VARCHAR(100),

    perceived_colour_value_id INTEGER,
    perceived_colour_value_name VARCHAR(100),

    perceived_colour_master_id INTEGER,
    perceived_colour_master_name VARCHAR(100),

    department_no INTEGER,
    department_name VARCHAR(150),

    index_code VARCHAR(10),
    index_name VARCHAR(100),
    index_group_no INTEGER,
    index_group_name VARCHAR(100),

    section_no INTEGER,
    section_name VARCHAR(150),

    garment_group_no INTEGER,
    garment_group_name VARCHAR(100),

    detail_desc TEXT
);


-- ============================================================================
-- 3. Date Dimension
-- ============================================================================

CREATE TABLE warehouse.dim_date (
    date_key INTEGER PRIMARY KEY,
    date_actual DATE NOT NULL UNIQUE,

    calendar_year SMALLINT NOT NULL,
    calendar_quarter SMALLINT NOT NULL,
    month_number SMALLINT NOT NULL,
    month_name VARCHAR(15) NOT NULL,
    week_number SMALLINT NOT NULL,
    day_of_month SMALLINT NOT NULL,
    day_of_week SMALLINT NOT NULL,
    day_name VARCHAR(15) NOT NULL,
    is_weekend BOOLEAN NOT NULL
);


-- ============================================================================
-- 4. Sales Channel Dimension
-- ============================================================================

CREATE TABLE warehouse.dim_sales_channel (
    channel_key SMALLINT PRIMARY KEY,
    sales_channel_id SMALLINT NOT NULL UNIQUE,
    channel_name VARCHAR(50) NOT NULL
);
