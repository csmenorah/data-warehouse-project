use DataWarehouse;

-- Derive product category id (cat_id) from product key (prd_key) and check if derived 
-- cat_id exists in bronze.crm_sales_details table and also check if derived prd_key exists in bronze.crm_sales_details table
-- and also reduce the product key to the last 5 characters and check if it exists in bronze.crm_sales_details table
select 
    TRIM(SUBSTRING(prd_key, 7, LEN(prd_key))) prd_key -- deriving prd_key from source prd_key
    ,TRIM(REPLACE(SUBSTRING(prd_key,1,5),'-','_')) cat_id -- deriving cat_id from prd_key
FROM [DataWarehouse].[bronze].[crm_prd_info]
WHERE TRIM(SUBSTRING(prd_key, 7, LEN(prd_key))) NOT IN (SELECT TRIM(sls_prd_key) FROM bronze.crm_sales_details)


-- Check for unwanted spaces
select prd_nm
from bronze.crm_prd_info
where prd_nm != trim(prd_nm) or prd_nm is NULL

--Checking for nulls or (-ve) numbers in product cost
select prd_cost
from bronze.crm_prd_info
where prd_cost < 0 or prd_cost is NULL

-- Data Standardization & Consistency Check: Check for distinct product lines in bronze.crm_prd_info table
select DISTINCT prd_line
    ,case TRIM(UPPER(prd_line))
        WHEN 'M' THEN 'Mountain'
        WHEN 'R' THEN 'Road'
        WHEN 'T' THEN 'Touring'
        WHEN 'S' THEN 'Other Sales'
        ELSE 'n/a'
    END as prd_line
from bronze.crm_prd_info


-- Check for Invalid Date orders
select 
    prd_start_dt, 
    prd_end_dt
    ,CAST([prd_start_dt] AS DATE) prd_start_tm
    ,CAST(CAST(LEAD(prd_start_dt) OVER (PARTITION BY TRIM(SUBSTRING(prd_key, 7, LEN(prd_key)))  ORDER BY prd_start_dt ASC) as DATETIME) - 1 AS DATE) AS prd_end_dt
from bronze.crm_prd_info
where prd_start_dt > prd_end_dt  or prd_start_dt is NULL or prd_end_dt is NULL
