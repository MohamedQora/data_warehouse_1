/*

create database and schemas for data warehouse
----------

this script will create the database and schemas for the data warehouse.
if the database already exists, it will be dropped and recreated.

warning:
running this script will delete all data in the database, so use with caution.
or ensure that you have a backup of the data before running this script.

*/

-- create database for the data warehouse
drop database if exists data_warehouse with (force);
Create database data_warehouse;


-- create schemas for the data warehouse
CREATE SCHEMA IF NOT EXISTS bronze;

CREATE SCHEMA IF NOT EXISTS silver;

CREATE SCHEMA IF NOT EXISTS gold;





