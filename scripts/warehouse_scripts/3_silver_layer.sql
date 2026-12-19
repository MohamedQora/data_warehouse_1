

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
    sales_order_date date,
    sales_ship_date date,
    sales_due_date date,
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
    birth_date date,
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





/*

Stored procedure: load silver layer (bronze -->> silver)

script purpose: 
    this stored procedure performs the etl (extract, transform, load) process to 
    populate the 'silver' schema tables from the 'bronze' schema.

Action performed:
    - truncate silver tables.
    - inserts transformed and cleansed data from bronze into silver tables.

Calling the procedure: 
    call silver.insert_date()

*/


--============================= =============================
-- Inserting cleaned data from bronze tables into silver schema tables
--============================= =============================


CREATE OR REPLACE PROCEDURE silver.insert_data()
LANGUAGE plpgsql
AS $$
Declare
    start_time timestamp;
    end_time timestamp;
    batch_start_time timestamp;
    batch_end_time timestamp;

begin

    batch_start_time := clock_timestamp();
------------------------------
    start_time := clock_timestamp();
    Truncate silver.customer;
    insert into silver.customer(
        customer_id,
        customer_key,
        first_name,
        last_name,
        marital_status,
        gender,
        create_date
    )

    select 
        customer_id,
        customer_key,
        trim(first_name) as first_name,
        trim(last_name) as last_name,
        case
            when upper(trim(marital_status)) = 'M' then 'Married'
            when upper(trim(marital_status)) = 'S' then  'Single'
            else marital_status
        end as marital_status,
        case
            when upper(trim(gender)) = 'M' then 'Male'
            when upper(trim(gender)) = 'F' then  'Female'
            else gender
        end as gender,
        create_date
    from (
        select * ,
            row_number() over (partition by customer_id order by create_date desc) as dup_flag
        from bronze.customer
        where customer_id is not null)
    where dup_flag = 1;
    end_time := clock_timestamp();




    --=============================
    -- Product table cleaning query
    --=============================

    start_time := clock_timestamp();

    Truncate silver.product;
    INSERT INTO silver.product (
        product_id,
        category_id,
        product_key,
        product_name,
        product_cost,
        product_line,
        product_start_date,
        product_end_date
    )

    select 
        product_id,
        replace(substring(product_key,1,5),'-','_')as category_id,
        substring(product_key, 7, length(product_key)) as product_key,
        product_name,
        coalesce(product_cost,0) product_cost,
        case
            when upper(trim(product_line)) = UPPER(TRIM('R')) then 'Road'
            when upper(trim(product_line)) = UPPER(TRIM('S')) then 'Other Sales'
            when upper(trim(product_line)) = UPPER(TRIM('m')) then 'Mountain'
            when upper(trim(product_line)) =  UPPER(TRIM('t')) then 'Touring'
            else upper(trim(product_line))
        end as product_line,
        product_start_date,
        lead(product_start_date) over (partition by product_key order by product_start_date)-1 as prod_end_date 
    from bronze.product;
    end_time := clock_timestamp();




    --=============================
    -- Sales table cleaning query
    --=============================

    start_time := clock_timestamp();

    Truncate silver.sales;
    Insert into silver.sales(
        sales_order_number,
        sales_product_key,
        sales_customer_id,
        sales_order_date,
        sales_ship_date, 
        sales_due_date,
        sales_quantity,
        sales_price,
        sales_sales
    )

    Select 
        sales_order_number,
        sales_product_key,
        sales_customer_id,
        case 
            when sales_order_date::int <= 0 or length(sales_order_date) != 8 then NULL
            else to_date(sales_order_date::varchar(10), 'yyyymmdd')
        end as sales_order_date,  
        case 
            when sales_ship_date::int <= 0 or length(sales_ship_date) != 8 then NULL
            else to_date(sales_ship_date::varchar(10), 'yyyymmdd')
        end as sales_ship_date,
        case 
            when sales_due_date::int <= 0 or length(sales_due_date) != 8 then NULL
            else to_date(sales_due_date::varchar(10), 'yyyymmdd')
        end as sales_due_date,
        sales_quantity,
        case 
            when sales_price is null or sales_price <=0 
                then sales_sales/nullif(sales_quantity, 0)
            else sales_price
        end as sales_price,
        case 
            when sales_sales <= 0 or sales_sales is null or sales_sales != sales_quantity * abs(sales_price) 
                then sales_quantity * abs(sales_price )
            else sales_sales 
        end as sales_sales
    from bronze.sales;
    end_time := clock_timestamp();




    --=============================
    -- erp_customer table cleaning query
    --=============================

    start_time := clock_timestamp();

    Truncate silver.erp_customer;
    INSERT INTO silver.erp_customer(
        cid,
        birth_date,
        gender
    )

    SELECT
        case
            when substring(cid, 1,3) = 'NAS' then substring(cid,4,length(cid))
            else cid
        end as cid, 
        case
            when birth_date > now() then NULL
            else birth_date
        end as birth_date,
        case
            when upper(trim(gender)) = 'M' then 'Male'
            when upper(trim(gender)) = 'F' then 'Female'
            when trim(gender) = '' then null
            else gender
        end as gender
    from bronze.erp_customer;
    end_time := clock_timestamp();





    --=============================
    -- location table cleaning query
    --=============================

    start_time := clock_timestamp();
    Truncate silver.location;
    insert into silver.location(
        cid,
        country
    )

    select 
        replace(cid,'-','') as cid,
        CASE 
            WHEN UPPER(TRIM(country)) IN ('US', 'USA', 'UNITED STATES') THEN 'United States'
            WHEN UPPER(TRIM(country)) IN ('DE', 'GERMANY') THEN 'Germany'
            ELSE NULLIF(TRIM(country), '')
        END as country
    from bronze.location;
    end_time := clock_timestamp();




    --=============================
    -- category table cleaning query
    --=============================

    start_time := clock_timestamp();
    Truncate silver.category;
    Insert into silver.category(
        id, 
        category,
        subcategory,
        maintenance
    )

    select 
        id, 
        category,
        subcategory,
        maintenance
    from bronze.category;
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

End
$$


call silver.insert_data()