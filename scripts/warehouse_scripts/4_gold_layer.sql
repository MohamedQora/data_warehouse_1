-- dropping existing tables 
drop table if EXISTS gold.fact_sales;
drop table if exists gold.dim_products;
drop table if exists gold.dim_customers;


-- create dim_customers table in the gold layer
     
    create table if not exists gold.dim_customers(
        customer_sug_key bigint primary key,
        customer_id int unique not null,
        customer_key VARCHAR(25),
        first_name VARCHAR(25),
        last_name varchar(25),
        country varchar(50),
        marital_status VARCHAR(25),
        gender VARCHAR(25),
        birth_date date,
        create_date date,
        gold_create_date timestamp default current_timestamp

    );


-- create gold.dim_products table in the gold layer
create table if not exists gold.dim_products(
    product_sug_key bigint primary key,
    product_id int,
    product_key VARCHAR(25) unique not null,
    product_name VARCHAR(50),
    category_id VARCHAR(12),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    maintenance varchar(12),
    product_cost DECIMAL(12,2),
    product_line VARCHAR(25),
    product_start_date date,
    gold_create_date TIMESTAMP default CURRENT_TIMESTAMP
);



-- create gold.fact_sales table

create table if not EXISTS gold.fact_sales(
    order_number VARCHAR(25),
    product_key BIGINT ,
    customer_key BIGINT ,
    order_date date,
    ship_date date,
    due_date date,
    sales DECIMAL(12,2),
    quantity int,
    price DECIMAL(12,2),
    gold_create_date timestamp default CURRENT_TIMESTAMP,
    constraint fk_fact_sales_customer
        foreign key (customer_key) references gold.dim_customers(customer_sug_key),
    constraint fk_fact_sales_product
        foreign key (product_key) references gold.dim_products(product_sug_key)
);

-- creating indexes for faster dashboards
    create INDEX idx_sales_customer on gold.fact_sales(customer_key);
    create INDEX idx_sales_product on gold.fact_sales(product_key); 
    create INDEX idx_sales_order_date on gold.fact_sales(order_date);

    
-- inserting data into gold layer tables using full load
create or replace PROCEDURE gold.insert_data()
LANGUAGE plpgsql
AS $$
DECLARE 
    batch_start_time TIMESTAMP;
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    batch_end_time TIMESTAMP;

BEGIN

    batch_start_time := clock_timestamp();
------------- create dim_customers and insert data 
    
    TRUNCATE table gold.dim_products, gold.dim_customers, gold.fact_sales;
    

--inserting data into gold.dim_customers
    start_time := clock_timestamp();
    INSERT INTO gold.dim_customers(
        customer_sug_key,
        customer_id,
        customer_key,
        first_name,
        last_name,
        country,
        marital_status,
        gender,
        birth_date,
        create_date
    )

    select
        row_number() over (order by create_date, cc.customer_id) as customer_sug_key,
        customer_id,
        customer_key,
        first_name,
        last_name,
        el.country as country,
        marital_status,
        case 
            when cc.gender is not null then cc.gender
            else coalesce(ec.gender, 'n/a')
        end as gender,
        ec.birth_date as birth_date,
        create_date
    from silver.customer as cc
    left join silver.erp_customer as ec
    on cc.customer_key = ec.cid
    left join silver.location as el
    on el.cid = cc.customer_key;
    end_time := clock_timestamp();


-- inserting data into the gold.dim_products

    start_time := clock_timestamp();    
    insert into gold.dim_products(
        product_sug_key,
        product_id,
        product_key,
        product_name,
        category_id,
        category,
        subcategory,
        maintenance,
        product_cost,
        product_line,
        product_start_date
    )
    select 
        row_number() over (order by p.product_start_date, p.product_id) as product_sug_key,
        p.product_id,
        p.product_key,
        p.product_name,
        p.category_id,
        c.category as category,
        c.subcategory as subcategory,
        c.maintenance as maintenance,
        product_cost,
        product_line,
        product_start_date
    from silver.product as p
    left join silver.category as c
    on p.category_id = c.id
    where p.product_end_date is null;
    end_time := clock_timestamp();


--inserting data into gold.fact_sales
    start_time := clock_timestamp();
    INSERT INTO gold.fact_sales(
        order_number,
        product_key,
        customer_key,
        order_date,
        ship_date,
        due_date,
        sales,
        quantity,
        price
    )

    select 
        sales_order_number as order_number,
        dp.product_sug_key as product_key,
        dc.customer_sug_key as customer_key,
        sales_order_date as order_date,
        sales_ship_date as ship_date,
        sales_due_date as due_date,
        sales_sales as sales,
        sales_quantity as quantity,
        sales_price as price
    from silver.sales as s
    left join gold.dim_customers as dc
    on s.sales_customer_id = dc.customer_id
    left join gold.dim_products as dp
    on s.sales_product_key = dp.product_key;
    end_time := clock_timestamp();



batch_end_time := clock_timestamp();

    raise notice '==========================================';
    raise notice 'Data loading into gold layer completed successfully';
    raise notice 'Batch Start Time: %', batch_start_time;
    raise notice 'Batch End Time: %', batch_end_time;
    raise notice 'Total Time Taken: %', extract(epoch from(batch_end_time - batch_start_time)) || ' seconds';
    raise notice '==========================================';

EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'ERROR OCCURRED DURING LOADING Gold LAYER';
    RAISE NOTICE 'Error Message: %', SQLERRM;
    RAISE NOTICE 'Error Code: %', SQLSTATE;
    RAISE NOTICE '==========================================';

End
$$

call gold.insert_data()





