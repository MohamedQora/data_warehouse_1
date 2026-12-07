/*

creating the tables in the bronze schema for the data warehouse

*/

-- create CRM Tables

-- customer table
drop table if exists bronze.customer;
create table if not exists bronze.customer (
    customer_id int,
    customer_key varchar(50),
    first_name varchar(50),
    last_name varchar(50),
    marital_status varchar(10),
    gender varchar(10),
    create_date date
);


-- product table
drop table if exists bronze.product;
CREATE TABLE IF NOT EXISTS bronze.product (
    product_id int,
    product_key varchar(50),
    product_name varchar(100),
    product_cost decimal(10,2),
    product_line varchar(50),
    product_start_date date,
    product_end_date date
);


-- sales table
drop table if exists bronze.sales;
create table if not exists bronze.sales (
    sales_order_number varchar(50),
    sales_product_key varchar(50),
    sales_customer_id int,
    sales_order_date text,
    sales_ship_date text,
    sales_due_date text,
    sales_sales decimal(10,2),
    sales_quantity int,
    sales_price decimal(10,2)
);


------------
-- ERP Tables

-- erp customer table
drop table if exists bronze.erp_customer;
create table if not exists bronze.erp_customer (
    cid text,
    begin_date date,
    gender varchar(10)
);


-- location table
drop table if exists bronze.location;
create table if not exists bronze.location (
    cid text,
    country varchar(50)
);

-- category table
drop table if exists bronze.category;create table if not exists bronze.category (
    id text,
    category varchar(50),
    subcategory varchar(50),
    maintenance varchar(50)
);

alter table bronze.category
alter column id type text using id::text;



----------------------------------
-- Inserting data into the tables in the bronze schema for the data warehouse
----------------------------------

-- CRM Tables

-- stored procedure to insert data into the tables in the bronze schema 
CREATE OR REPLACE PROCEDURE bronze.insert_data()
LANGUAGE plpgsql
AS $$
Declare
    start_time timestamp;
    end_time timestamp;
    batch_start_time timestamp;
    batch_end_time timestamp;

BEGIN

    batch_start_time := clock_timestamp();

    -- Insert data into the customer table
    start_time := clock_timestamp();
    TRUNCATE TABLE bronze.customer;
    COPY bronze.customer 
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\customer.csv' 
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();


    -- Insert data into the product table
    start_time := clock_timestamp();
    TRUNCATE TABLE bronze.product;
    COPY bronze.product
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\product.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    -- Insert data into the sales table
    start_time := clock_timestamp();
    TRUNCATE TABLE bronze.sales;
    COPY bronze.sales
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\sales.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    --- ERP Tables

    -- Insert data into the erp_customer table
    start_time := clock_timestamp();
    TRUNCATE TABLE bronze.erp_customer;
    COPY bronze.erp_customer
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\erp_customer.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    -- Insert data into the location table
    start_time := clock_timestamp();
    TRUNCATE TABLE bronze.location;
    COPY bronze.location
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\location.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    -- Insert data into the category table 
    start_time := clock_timestamp();
    TRUNCATE TABLE bronze.category;
    COPY bronze.category
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\category.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    
    batch_end_time := clock_timestamp();
    raise notice '==========================================';
    raise notice 'Data loading into bronze layer completed successfully';
    raise notice 'Batch Start Time: %', batch_start_time;
    raise notice 'Batch End Time: %', batch_end_time;
    raise notice 'Total Time Taken: %', extract(epoch from(batch_end_time - batch_start_time)) || ' seconds';
    raise notice '==========================================';

EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'ERROR OCCURRED DURING LOADING BRONZE LAYER';
    RAISE NOTICE 'Error Message: %', SQLERRM;
    RAISE NOTICE 'Error Code: %', SQLSTATE;
    RAISE NOTICE '==========================================';

END;
$$;




-- calling the stored procedure to insert data into the tables in the bronze schema
CALL bronze.insert_data();

 