
-- exploring and understanding the data in the silver layer
select * from bronze.customer limit 5;

select * from bronze.product limit 5;

select * from bronze.sales limit 5;

select * from bronze.erp_customer limit 5;

select * from bronze.location limit 5;

select * from bronze.category limit 5;



-- creating the new schema for the silver layer

/*

creating the tables in the silver schema for the data warehouse

*/

-- create CRM Tables

-- customer table
drop table if exists silver.customer;
create table if not exists silver.customer (
    customer_id int,
    customer_key varchar(50),
    first_name varchar(50),
    last_name varchar(50),
    marital_status varchar(10),
    gender varchar(10),
    create_date date,
    dwh_create_date timestamp default current_timestamp
);


-- product table
drop table if exists silver.product;
CREATE TABLE IF NOT EXISTS silver.product (
    product_id int,
    category_id varchar(25),
    product_key varchar(50),
    product_name varchar(100),
    product_cost decimal(10,2),
    product_line varchar(50),
    product_start_date date,
    product_end_date date,
    dwh_create_date timestamp default current_timestamp

);


-- sales table
drop table if exists silver.sales;
create table if not exists silver.sales (
    sales_order_number varchar(50),
    sales_product_key varchar(50),
    sales_customer_id int,
    sales_order_date text,
    sales_ship_date text,
    sales_due_date text,
    sales_sales decimal(10,2),
    sales_quantity int,
    sales_price decimal(10,2),
    dwh_create_date timestamp default current_timestamp
);


------------
-- ERP Tables

-- erp customer table
drop table if exists silver.erp_customer;
create table if not exists silver.erp_customer (
    cid text,
    begin_date date,
    gender varchar(10),
    dwh_create_date timestamp default current_timestamp
);


-- location table
drop table if exists silver.location;
create table if not exists silver.location (
    cid text,
    country varchar(50),
    dwh_create_date timestamp default current_timestamp
);

-- category table
drop table if exists silver.category;
create table if not exists silver.category (
    id text,
    category varchar(50),
    subcategory varchar(50),
    maintenance varchar(50),
    dwh_create_date timestamp default current_timestamp
);



----------------------------------
-- Inserting data into the tables in the silver schema for the data warehouse
----------------------------------

-- CRM Tables

-- stored procedure to insert data into the tables in the silver schema 
CREATE OR REPLACE PROCEDURE silver.insert_data()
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
    TRUNCATE TABLE silver.customer;
    COPY silver.customer (
        customer_id,
        customer_key,
        first_name,
        last_name,
        marital_status,
        gender,
        create_date
    )
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\customer.csv' 
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();


    -- Insert data into the product table
start_time := clock_timestamp();
    TRUNCATE TABLE silver.product;
    COPY silver.product (
        product_id,
        product_key,
        product_name,
        product_cost,
        product_line,
        product_start_date,
        product_end_date
    )
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\product.csv'
    DELIMITER ',' CSV HEADER;
end_time := clock_timestamp();

    -- Insert data into the sales table
    start_time := clock_timestamp();
    TRUNCATE TABLE silver.sales;
    COPY silver.sales (
        sales_order_number,
        sales_product_key,
        sales_customer_id,
        sales_order_date,
        sales_ship_date,
        sales_due_date,
        sales_sales,
        sales_quantity,
        sales_price
    )
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\sales.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    --- ERP Tables

    -- Insert data into the erp_customer table
    start_time := clock_timestamp();
    TRUNCATE TABLE silver.erp_customer;
    COPY silver.erp_customer (
        cid,
        begin_date,
        gender
    )
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\erp_customer.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    -- Insert data into the location table
    start_time := clock_timestamp();
    TRUNCATE TABLE silver.location;
    COPY silver.location (
        cid,
        country
    )
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\location.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    -- Insert data into the category table 
    start_time := clock_timestamp();
    TRUNCATE TABLE silver.category;
    COPY silver.category (
        id,
        category,
        subcategory,
        maintenance
    )
    FROM 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\category.csv'
    DELIMITER ',' CSV HEADER;
    end_time := clock_timestamp();

    
    batch_end_time := clock_timestamp();
    raise notice '==========================================';
    raise notice 'Data loading into silver layer completed successfully';
    raise notice 'Batch Start Time: %', batch_start_time;
    raise notice 'Batch End Time: %', batch_end_time;
    raise notice 'Total Time Taken: %', extract(epoch from(batch_end_time - batch_start_time)) || ' seconds';
    raise notice '==========================================';

EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'ERROR OCCURRED DURING LOADING silver LAYER';
    RAISE NOTICE 'Error Message: %', SQLERRM;
    RAISE NOTICE 'Error Code: %', SQLSTATE;
    RAISE NOTICE '==========================================';

END;
$$;





-- calling the stored procedure to insert data into the tables in the silver schema
CALL silver.insert_data();







