# Data Catalog for Gold Layer

## Overview
The **Gold Layer** is the business-level data representation structured to support analytical and reporting use cases. It consists of **dimension tables** and **fact tables** designed in a Star Schema model for specific business metrics.

---

### 1. **gold.dim_customers**
- **Purpose:** Stores customer details enriched with demographic and geographic data.
- **Columns:**

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `customer_sug_key` | `BIGINT` | Surrogate key uniquely identifying each customer record in the dimension table (Primary Key in this layer). |
| `customer_id` | `INT` | Unique numerical identifier assigned to each customer. |
| `customer_key` | `VARCHAR(50)` | The source primary key (business key), but not the primary key in this layer as the surrogate key is the primary key. |
| `first_name` | `VARCHAR(50)` | The customer's first name, as recorded in the system. |
| `last_name` | `VARCHAR(50)` | The customer's last name or family name. |
| `country` | `VARCHAR(50)` | The country of residence for the customer (e.g., `'Australia'`), sourced from location data. |
| `marital_status` | `VARCHAR(50)` | The marital status of the customer (e.g., `'Married'`, `'Single'`). |
| `gender` | `VARCHAR(50)` | The gender of the customer (e.g., `'Male'`, `'Female'`, `'n/a'`), prioritizing CRM data with ERP as a fallback. |
| `birth_date` | `DATE` | The date of birth of the customer, formatted as YYYY-MM-DD (e.g., `1971-10-06`). |
| `create_date` | `DATE` | The date and time when the customer record was created in the system. |

---

### 2. **gold.dim_products**
- **Purpose:** Provides information about current active products and their attributes (`product_end_date IS NULL`).
- **Columns:**

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `product_sug_key` | `BIGINT` | Surrogate key uniquely identifying each product record in the product dimension table (Primary Key in this layer). |
| `product_id` | `INT` | Unique numerical identifier assigned to the product for internal tracking and referencing. |
| `product_key` | `VARCHAR(50)` | The source primary key (business key) representing a structured alphanumeric code used to categorize or identify the specific product (e.g., `'CO-RF-FR-R92B-58'`). |
| `product_name` | `VARCHAR(50)` | Descriptive name of the product, including key details such as type, color, and size. |
| `category_id` | `VARCHAR(50)` | Unique identifier for the product's category, linking to its high-level classification. |
| `category` | `VARCHAR(50)` | The broader classification of the product (e.g., `'Bikes'`, `'Components'`) to group related items. |
| `subcategory` | `VARCHAR(50)` | A more detailed classification of the product within the category, such as product type. |
| `maintenance` | `VARCHAR(50)` | Indicates whether the product requires maintenance (e.g., `'Yes'`, `'No'`). |
| `product_cost` | `INT` | The cost or base price of the product, measured in monetary units. |
| `product_line` | `VARCHAR(50)` | The specific product line or series to which the product belongs (e.g., `'Road'`, `'Mountain'`). |
| `product_start_date` | `DATE` | The date when the product became available for sale or use, stored in YYYY-MM-DD format. |

---

### 3. **gold.fact_sales**
- **Purpose:** Stores transactional sales data for analytical purposes, linking customer and product dimensions via surrogate keys.
- **Columns:**

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `order_number` | `VARCHAR(50)` | A unique alphanumeric identifier for each sales order (e.g., `'SO54496'`). |
| `product_key` | `BIGINT` | Surrogate key linking the order to the product dimension table (`gold.dim_products.product_sug_key`). |
| `customer_key` | `BIGINT` | Surrogate key linking the order to the customer dimension table (`gold.dim_customers.customer_sug_key`). |
| `order_date` | `DATE` | The date when the order was placed. |
| `ship_date` | `DATE` | The date when the order was shipped to the customer. |
| `due_date` | `DATE` | The date when the order payment was due. |
| `sales` | `INT` | The total monetary value of the sale for the line item, in whole currency units (e.g., `25`). |
| `quantity` | `INT` | The number of units of the product ordered for the line item (e.g., `1`). |
| `price` | `INT` | The price per unit of the product for the line item, in whole currency units (e.g., `25`). |
