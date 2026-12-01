
/*
===============================================================================
Project: H&M Customer Retention & Purchase Intelligence
File: create_staging_tables.sql
Schema: staging

Purpose:
Create raw staging tables for the three H&M source datasets.

Tables:
1. staging.stg_articles
2. staging.stg_customers
3. staging.stg_transactions

Design decisions:
- Column types reflect the existing staging table definitions.
- All columns are nullable to support raw data ingestion.
- No primary keys or foreign keys are enforced in staging.
- Data quality checks are handled by separate validation scripts.
- No source records are transformed or deleted during ingestion.
===============================================================================
*/


-- ============================================================================
-- 1. Create staging schema
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;


-- ============================================================================
-- 2. Create article staging table
-- ============================================================================

CREATE TABLE IF NOT EXISTS staging.stg_articles (
    article_id VARCHAR(10),
    product_code VARCHAR(10),
    prod_name TEXT,
    product_type_no INTEGER,
    product_type_name TEXT,
    product_group_name TEXT,
    graphical_appearance_no INTEGER,
    graphical_appearance_name TEXT,
    colour_group_code INTEGER,
    colour_group_name TEXT,
    perceived_colour_value_id INTEGER,
    perceived_colour_value_name TEXT,
    perceived_colour_master_id INTEGER,
    perceived_colour_master_name TEXT,
    department_no INTEGER,
    department_name TEXT,
    index_code VARCHAR(5),
    index_name TEXT,
    index_group_no INTEGER,
    index_group_name TEXT,
    section_no INTEGER,
    section_name TEXT,
    garment_group_no INTEGER,
    garment_group_name TEXT,
    detail_desc TEXT
);


-- ============================================================================
-- 3. Create customer staging table
-- ============================================================================

CREATE TABLE IF NOT EXISTS staging.stg_customers (
    customer_id VARCHAR(64),
    fn SMALLINT,
    active SMALLINT,
    club_member_status TEXT,
    fashion_news_frequency TEXT,
    age SMALLINT,
    postal_code VARCHAR(64)
);


-- ============================================================================
-- 4. Create transaction staging table
-- ============================================================================

CREATE TABLE IF NOT EXISTS staging.stg_transactions (
    t_dat DATE,
    customer_id VARCHAR(64),
    article_id VARCHAR(10),
    price NUMERIC,
    sales_channel_id SMALLINT
);
