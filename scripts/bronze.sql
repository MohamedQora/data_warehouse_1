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

-- insert data into the customer table
copy bronze.customer 
from 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\customer.csv' 
delimiter ',' csv header;

-- insert data into the product table
copy bronze.product
from 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\product.csv'
delimiter ',' csv header;

-- insert data into the sales table
copy bronze.sales
from 'F:\data_warehouse\data_warehouse_1\datasets\source_crm\sales.csv'
delimiter ',' csv header;


--- ERP Tables

-- insert data into the erp_customer table
copy bronze.erp_customer
from 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\erp_customer.csv'
delimiter ',' csv header;

-- insert data into the location table
copy bronze.location
from 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\location.csv'
delimiter ',' csv header;

-- insert data into the category table 
copy bronze.category
from 'F:\data_warehouse\data_warehouse_1\datasets\source_erp\category.csv'
delimiter ',' csv header;

