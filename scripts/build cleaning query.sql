===============================================
-- profiling and cleaning the data in the silver layer 
===============================================


-- finding the duplicates in the customer table based on the customer_id column
select customer_id, count(distinct customer_id)
from silver.customer
group by customer_id
having count(distinct customer_id) > 1;



-- cleaning duplicated customer_id
select * from silver.customer 
where customer_id = 29473;

-- deleting the duplicated record that has more null values and keeping the latest updated record based on the create_date column
delete from silver.customer 
where customer_id = 29473 and last_name is null;


-- cleaning duplicated customer_id
select * from silver.customer 
where customer_id = 29449;

-- deleting the duplicated record that has more null values and keeping the latest updated record based on the create_date column
delete from silver.customer 
where customer_id = 29449 and first_name is null;


--- cleaning duplicated customer_id
select * from silver.customer 
where customer_id = 29433;

-- deleting the duplicated record that has more null values and keeping the latest updated record based on the create_date column
delete from silver.customer 
where customer_id = 29433 and first_name is null;


--- cleaning duplicated customer_id
select * from silver.customer 
where customer_id = 29466;

-- deleting the duplicated record that has more null values and keeping the latest updated record based on the create_date column
delete from silver.customer 
where customer_id = 29466 and gender is null;


--- cleaning duplicated customer_id
select * from silver.customer 
where customer_id = 29483;

-- deleting the duplicated record that has more null values and keeping the latest updated record based on the create_date column
delete from silver.customer 
where customer_id = 29483 and first_name is null;



/*
alternate approach to clean duplicates in the customer table based on the customer_id column

select * from (
*, 
row_number() over(partition by customer_id order by create_date desc) as flag_dup
from silver.customer
) as unique_customers
where flag_dup == 1;

*/

-- testing trimming of the first_name and last_name columns in the customer table
select first_name, trim(first_name), last_name,trim(last_name)
from silver.customer
limit 5;


-- update the first_name and last_name columns in the customer table to remove leading and trailing spaces
update silver.customer
set first_name = trim(first_name),
    last_name = trim(last_name)



-- confusing values in the marital_status and gender columns in the customer table 

-- exploring the marital_status column in the customer table
select
    marital_status,
    case
        when upper(trim(marital_status)) = 'M' then 'Married'
        when upper(trim(marital_status)) = 'S' then  'Single'
        else marital_status
        end as marital_status_cleaned
from silver.customer;


-- update the marital_status column in the customer table to clean the values
update silver.customer
set marital_status = case
        when upper(trim(marital_status)) = 'M' then 'Married'
        when upper(trim(marital_status)) = 'S' then  'Single'
        else marital_status
        end;

-- validate
select marital_status from silver.customer

-- exploring the gender column in the customer table
select 
    gender,
    case
        when upper(trim(gender)) = 'M' then 'Male'
        when upper(trim(gender)) = 'F' then  'Female'
        else gender
        end as gender_cleaned
from silver.customer;


-- update the gender column in the customer table to clean the values
update silver.customer
set gender = case
        when upper(trim(gender)) = 'M' then 'Male'
        when upper(trim(gender)) = 'F' then  'Female'
        else gender
        end;
        

select * from silver.customer