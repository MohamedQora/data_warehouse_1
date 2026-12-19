# SQL Data Warehouse Project (PostgreSQL)

Welcome to the **Data Warehouse** repository! This project demonstrates an end-to-end data warehousing and ETL pipeline built in **PostgreSQL**, implementing the **Medallion Architecture** (Bronze, Silver, and Gold layers) to transform raw CRM and ERP data into an analytics-ready Star Schema.

---

## Data Architecture

The data warehouse follows the **Medallion Architecture** across three distinct schemas in PostgreSQL:

![Data Flow Diagram](docs/data_flow_diagram.jpg)

1. **Bronze Layer (`bronze`):** Stores raw data ingested directly from source CRM and ERP CSV files using PostgreSQL `COPY` commands without structural transformations.
2. **Silver Layer (`silver`):** Cleanses, standardizes, deduplicates, and normalizes the raw data using a Full Load (`TRUNCATE` + `INSERT`) strategy to ensure high data quality.
3. **Gold Layer (`gold`):** Stores business-ready **physical tables** modeled into a **Star Schema** (Dimension and Fact tables) with primary/foreign key constraints, performance indexes, and generated surrogate keys (`ROW_NUMBER()`), loaded via a stored procedure (`gold.insert_data()`).

---

## Data Model (Gold Layer Star Schema)

The Gold layer models the business entities into a Star Schema consisting of one central fact table (`gold.fact_sales`) and two dimension tables (`gold.dim_customers` and `gold.dim_products`):

![Star Schema Data Model](docs/data_model.jpg)

* **`gold.dim_customers`:** Combines customer demographics and geographic location data across CRM and ERP sources, prioritizing CRM attributes with fallback logic. Includes `customer_sug_key` as the primary key and a `UNIQUE` constraint on `customer_id`.
* **`gold.dim_products`:** Consolidates active product attributes (`product_end_date IS NULL`) enriched with category and maintenance classifications. Includes `product_sug_key` as the primary key and a `UNIQUE` constraint on `product_key`.
* **`gold.fact_sales`:** Records transactional sales metrics (`sales`, `quantity`, `price`) and order dates linked via foreign keys (`customer_key`, `product_key`) referencing the dimension surrogate keys, backed by B-tree indexes for fast BI querying.

📖 For full column definitions, data types, and transformation rules, see the [Data Catalog](docs/data%20catalog.md).

---

## Repository Structure

```text
data_warehouse_1/
├── datasets/                  # Raw source datasets
│   ├── source_crm/            # CRM CSV files (customer.csv, product.csv, sales.csv)
│   └── source_erp/            # ERP CSV files (category.csv, erp_customer.csv, location.csv)
├── docs/                      # Project documentation & architecture diagrams
│   ├── data catalog.md        # Detailed Gold layer data dictionary
│   ├── data flow diagram.jpg  # Medallion architecture data lineage diagram
│   └── data model.jpg         # Gold layer Star Schema ERD diagram
├── scripts/                   # PostgreSQL DDL and ETL scripts
│   ├── 1_create_db.sql        # Database and schema creation (bronze, silver, gold)
│   ├── 2_bronze_layer.sql     # Bronze tables DDL and bulk CSV ingestion via COPY
│   ├── 3_silver_layer.sql     # Silver tables DDL and data cleaning/transformation pipeline
│   └── 4_gold_layer.sql       # Gold Star Schema tables, indexes, and gold.insert_data() procedure
└── README.md                  # Project overview and setup guide
```

---

## Key Data Engineering & Cleaning Highlights (PostgreSQL)

* **Full Load ETL Pipelines:** Implemented idempotent `TRUNCATE TABLE` + `INSERT INTO ... SELECT` patterns across both Silver and Gold layers, encapsulated in PL/pgSQL stored procedures with execution time logging (`clock_timestamp()`) and `EXCEPTION` error handling.
* **Date Parsing & Validation:** Converted integer `YYYYMMDD` fields into `DATE` types using `TO_DATE(..., 'YYYYMMDD')` guarded by `CASE WHEN` length and zero checks.
* **Data Standardization & Missing Values:** Standardized categorical codes (e.g., gender and marital status), handled `NULL` values with `COALESCE()` and `'n/a'` defaults, and sanitized negative prices using `ABS()`.
* **Historical Range Alignment:** Resolved overlapping product active periods using window functions (`LEAD()`) to calculate accurate `product_end_date` boundaries.
* **Referential Integrity & Query Optimization:** Generated deterministic warehouse surrogate keys (`customer_sug_key`, `product_sug_key`) via `ROW_NUMBER()`, enforced `PRIMARY KEY`, `FOREIGN KEY`, and `UNIQUE` constraints on Gold tables, and added indexes on `fact_sales` (`customer_key`, `product_key`, `order_date`) to accelerate downstream Power BI reporting.

---

## How to Run the Project

1. **Clone the repository:**
   ```bash
   git clone https://github.com/MohamedQora/data_warehouse_1.git
   cd data_warehouse_1
   ```
2. **Initialize the Database & Schemas:**
   Run `scripts/1_create_db.sql` in PostgreSQL (via psql, pgAdmin, or VS Code) to create the database and the `bronze`, `silver`, and `gold` schemas.
3. **Load the Bronze Layer:**
   Update the CSV file paths in `scripts/2_bronze_layer.sql` to match your local directory and execute the script to ingest the raw datasets.
4. **Transform & Load the Silver Layer:**
   Execute `scripts/3_silver_layer.sql` to clean, standardize, and load data from `bronze` into `silver`.
5. **Create & Load the Gold Layer Tables:**
   Execute `scripts/4_gold_layer.sql` to create the Star Schema physical tables (`dim_customers`, `dim_products`, `fact_sales`), build the indexes, and then run `CALL gold.insert_data();` to populate the Gold layer.

---

## Author

**Mohamed Qora**
* **LinkedIn:** [linkedin.com/in/mohamed-qora](https://www.linkedin.com/in/mohamed-qora/)
* **GitHub:** [github.com/MohamedQora](https://github.com/MohamedQora)
* **Portfolio:** [mydatafolio.com/p/mohamed-qora](https://mydatafolio.com/p/mohamed-qora)

---

*Inspired by the Data Warehouse architecture project by Baraa Khatib Salkini, adapted and engineered end-to-end in PostgreSQL.*