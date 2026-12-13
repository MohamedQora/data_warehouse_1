
-- create views for the gold layer


--- gold.dim_customers view:

create view gold.dim_customers as 
select
    row_number() over (order by create_date) as customer_sug_key,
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





-- gold.dim_products view

create view gold.dim_products as 
select 
    row_number() over (order by p.product_start_date) as product_sug_key,
    product_id,
    product_key,
    product_name,
    category_id,
    c.category as category,
    c.subcategory as subcategory,
    c.maintenance as maintenance,
    product_cost,
    product_line,
    product_start_date
from silver.product as p
left join silver.category as c
on p.category_id = c.id
where product_end_date is null;



-- gold.fact_sales

create view gold.fact_sales as 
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