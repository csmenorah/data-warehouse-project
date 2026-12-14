# SQL data-warehouse-project

## 📃 Project Requirements



Building a Data Warehouse (Data Engineering Project)



### Project Objective

To develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.



### Projet Specifications

• Data Sources: Import data from two source systems (ERP and CRM) provided as CSV files.

• Data Quality: Cleanse and resolve data quality issues prior to analysis.

• Integration: Combine both sources into a single, user-friendly data model designed for analytical queries.

• Scope: Focus on the latest dataset only; historization of data is not required.

• Documentation: Provide clear documentation of the data model to support both business stakeholders and analytics teams.

---

### General Project Development Principles
 • Naming conventions: Snake_case is use with lowercase letters and underscore (_) to seperate words.
 • Language: English is use for all names.

### Table Naming Conventions

#### Bronze Rules
 - All table names starts with the source system name. Tables names matches their original names without renaming.
 - `<sourcesystem>_<entity>`
    - `<sourcesystem>` : Name of source system (eg crm, erp).
    - `<entity>` : it is the Exact table name from the source system.
    - Example: crm_customer_info which is Customer information from the CRM system.

#### Silver Rules
 - All table names starts with the source system name. Tables names matches their original names without renaming.
 - `<sourcesystem>_<entity>`
    - `<sourcesystem>` : Name of source system (eg crm, erp).
    - `<entity>` : it is the Exact table name from the source system.
    - Example: crm_customer_info which is Customer information from the CRM system.

#### Gold Rules 
 - All names uses meaningful, business-aligned names for tables, starting with the category prefix.
 - `<category>_<entity>`
    - `<category>` : Describes the role of the table, such as dim (dimension) or fact (fact table).
    - `<entity>`: Descriptive name of the table, aligned with the business domain (eg customers, products, sales).
    - Examples: 
        - dim_customer which implies for customer data.
        - fact_sales which implies Fact table containing sales transactions.

#### Glossary of Category Patterns
 | **Pattern** | **Meaning** | **Example(s)** |
 | :--- | --- | --- |
 | dim_ | Dimention Table | dim_customer, dim_product |
 | fact_ | Fact Table | fact_sales |
 | agg_ | Aggregated table | agg_customers, agg_sales_monthly |


### Column Naming Conventions

#### Surrogate Keys
 - All primary keys in dimension tables is named with a suffix _key.
 - `<table_name>`_key 
    - `<table_name>` : Refers to the table or entity the key belongs to.
    - _key : A suffix indicating that this column is a surrogate key.
    - Example : `customer_key`, a system-generated surrogate key that uniquely identifies a customer dimension record.

#### Technical Columns (Meta Data Columns)
 These are extra columns added by the data engineer which do not origin from the source data such as (create_date, update_date, source_system, file_location)
 - All technical columns starts with the prefix dwh_, followed by a descriptive nown indicating the columns purpose.
 - **dwh_`<column_name>`**
    - dwh : Prefix exclusively for system generated metadata. 
    - `<column_name>` : Descriptive name indicatibng the column's purpose.
    - Example : dwh_load_date which is a system-generated column used to store the date when a record is loaded.

#### Stored Procedure
 - All stored procedures use to name data follows the nming patter : load_`<layer>`.
    - `<layer>` : Represents the layer being loaded, such as bronse, silver or gold. 
    - Example : 
        - load_bronze : It is a Stored procedure for loadig data into the Bronze layer.
        - load_silver : It is the stored procedure for loading data into the Silver layer. 

## 🏗️ Data Architecture

The data warehouse follows the **Medallion Architecture** pattern, organizing data into **Bronze**, **Silver**, and **Gold** layers:

![Data Warehouse Pipeline Layer Architecture](documentations/data_architectures/data_warehouse_project_layers_architecture.png)

1. **Bronze Layer (Raw Data)**: Stores raw data ingested directly from the source systems (ERP and CRM CSV files) into SQL Server tables via full-load batch processing (`TRUNCATE` & `INSERT`) without any transformations.
2. **Silver Layer (Clean & Standardized Data)**: Cleanses, standardizes, normalizes, and enriches data from the Bronze layer using stored procedures to prepare it for analysis.
3. **Gold Layer (Business-Ready Data)**: Integrates and aggregates cleansed data into analytical views modeled as a **Star Schema** (fact and dimension views) for BI & reporting, ad-hoc SQL queries, and machine learning.

### Layer Breakdown & Specifications

The diagram below outlines the definition, objectives, object types, load methods, transformations, data modeling, and target audience for each layer:

![Data Warehouse Processing Architure](documentations/data_architectures/data_warehouse_project_process_architecture.png)

### Tools Use
1. Database Management Systems
    - SQLSERVER Docker Image "mcr.microsoft.com/mssql/server"
    - PostgreSQL  Docker Image "postgres:latest"
    - MySQL Docker Image "mysql:latest"
2. VS Code / MS SQLSERVER/ PGAmin/ MySQL Workbench for SQL Script Writing and Database Management.
3. Notion for Project Management
    - https://app.notion.com/p/Data-Warehouse-Project_1-4308bb1f95ac8066b752d4e6f7f9fb6e?source=copy_link
4. Draw.io for Project Architure Design
    - https://viewer.diagrams.net/?lightbox=1&viewer-ui=modern&highlight=0000ff&nav=1&dark=auto#G1Co7yDtb7-rpVvX2ywBAemdYvWGdicKGU
5. MySQL Workbench Enhance Entity Relationship Diagram (EERD) diagraming tool for data modeling
6. GitHub for Code Repository


