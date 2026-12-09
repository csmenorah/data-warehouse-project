USE DataWarehouse
SELECT
    [sls_ord_num]
    ,[sls_prd_key]
    ,[sls_cust_id]
    ,CASE
        WHEN LEN(sls_order_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_order_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_order_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_order_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
    END AS sls_order_dt
    ,CASE
        WHEN LEN(sls_ship_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_ship_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_ship_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_ship_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
    END AS sls_ship_dt
    ,CASE
        WHEN LEN(sls_due_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_due_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_due_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_due_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
    END AS sls_due_dt
    ,[sls_sales]
    ,[sls_quantity]
    ,[sls_price]
FROM [DataWarehouse].[bronze].[crm_sales_details]
ORDER BY sls_order_dt




SELECT 
    [sls_ord_num]
    ,[sls_prd_key]
    ,[sls_cust_id]
    ,[sls_order_dt]
    ,[sls_ship_dt]
    ,[sls_due_dt]
    ,[sls_sales]
    ,[sls_quantity]
    ,[sls_price]
FROM [DataWarehouse].[bronze].[crm_sales_details]
WHERE sls_ord_num != TRIM(sls_ord_num)

-- Checking the intergrity of the data in bronze layer ([bronze].[crm_sales_details].sls_prd_key)  with the silver layer [DataWarehouse].[silver].[crm_prd_info]. 
-- The following queries will return the records that are not present in the silver layer.
SELECT 
    sls_prd_key
FROM [DataWarehouse].[bronze].[crm_sales_details]
WHERE sls_prd_key NOT IN (SELECT prd_key FROM [DataWarehouse].[silver].[crm_prd_info])

-- Checking the intergrity of the data in bronze layer ([bronze].[crm_sales_details].sls_cust_id)  with the silver layer [DataWarehouse].[silver].[crm_cust_info]. 
-- The following queries will return the records that are not present in the silver layer.
SELECT 
    sls_cust_id
FROM [DataWarehouse].[bronze].[crm_sales_details]
WHERE sls_cust_id NOT IN (SELECT cst_id FROM [DataWarehouse].[silver].[crm_cust_info])

-- Checking the quality of the data in bronze layer ([bronze].[crm_sales_details].sls_order_dt)  
-- with the silver layer [DataWarehouse].[silver].[crm_sales_details] to make sure there are no invalid dates or the length of a date value is less than 8. 
-- The following queries will return the records that are not present in the silver layer.
select 
    NULLIF(sls_order_dt, 0) sls_order_dt_1
    ,CASE
        WHEN LEN(sls_order_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_order_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_order_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_order_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE sls_order_dt
    END AS sls_order_dt_2
    ,CASE
        WHEN LEN(sls_ship_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_ship_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_ship_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_ship_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
    END AS sls_ship_dt
    ,CASE
        WHEN LEN(sls_due_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_due_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_due_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_due_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
    END AS sls_due_dt
from [DataWarehouse].[bronze].[crm_sales_details]
where sls_order_dt <= 0 OR LEN(sls_order_dt) != 8
ORDER BY sls_order_dt


-- Checking the quality of the data in bronze layer ([bronze].[crm_sales_details].sls_order_dt)
-- with the silver layer [DataWarehouse].[silver].[crm_sales_details] 
-- to make sure there is no order date that is greater than the current date.
select 
    sls_order_dt
    ,NULLIF(sls_order_dt, 0) sls_order_dt
from [DataWarehouse].[bronze].[crm_sales_details]
where
    LEN(sls_order_dt) = 8
    AND ISNUMERIC(sls_order_dt) = 1
    AND TRY_CAST(CAST(sls_order_dt AS VARCHAR(8)) AS DATE) IS NOT NULL
    AND CAST(CAST(sls_order_dt AS VARCHAR(8)) AS INT) > 
        CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT)


-- Checking to see if order date is greater than ship date or order date is greater than due date or ship date 
-- is greater than due date.
SELECT * 
FROM (SELECT
    [sls_ord_num]
    ,[sls_prd_key]
    ,[sls_cust_id]
    ,CASE
        WHEN LEN(sls_order_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_order_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_order_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_order_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
    END AS sls_order_dt
    ,CASE
        WHEN LEN(sls_ship_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_ship_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_ship_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_ship_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
    END AS sls_ship_dt
    ,CASE
        WHEN LEN(sls_due_dt) != 8 THEN NULL
        WHEN ISNUMERIC(sls_due_dt) = 0 THEN NULL
        WHEN TRY_CAST(CAST(sls_due_dt AS VARCHAR(8)) AS DATE) IS NULL THEN NULL
        WHEN CAST(CAST(sls_due_dt AS VARCHAR(8)) AS INT) > 
            CAST(REPLACE(CAST(Cast(GETDATE() AS DATE) AS VARCHAR),'-','') AS INT) THEN NULL
        ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
    END AS sls_due_dt
    ,[sls_sales]
    ,[sls_quantity]
    ,[sls_price]
FROM [DataWarehouse].[bronze].[crm_sales_details]) t
WHERE sls_order_dt > sls_ship_dt Or sls_order_dt > sls_due_dt or sls_ship_dt > sls_due_dt 

-- Checking Data Consistency between Sales, Quantity and Price
-- Business Rule => Sales = Price * Quantity
--  Sales Must not be zero or negative or nulls

-- 
-- This query checks data consistency between Sales, Quantity, and Price columns.
-- Business Rules enforced:
--   1. Sales should equal Price * Quantity.
--   2. Sales must not be zero, negative, or null.
--   3. If Sales is invalid, derive it as Price * Quantity.
--   4. If Price is invalid, derive it as Sales / Quantity.
--   5. If Quantity is invalid, derive it as Sales / Price.
--   6. All derived values use absolute values to ensure non-negativity.
-- The derived columns show the corrected values based on these rules.
--
SELECT DISTINCT
    sls_sales
    ,sls_quantity
    ,sls_price
    ,CASE 
        WHEN sls_sales IS NULL OR sls_sales <= 0  OR ABS(sls_sales) != ABS(sls_price) * ABS(sls_quantity)
            THEN ABS(sls_price) * ABS(sls_quantity)
        WHEN ABS(ABS(sls_sales) - (ABS(sls_price) * ABS(sls_quantity))) > 0
            THEN sls_sales
        ELSE ABS(sls_sales)
    END AS sls_sales_derived
    ,CASE
        WHEN sls_quantity IS NULL OR sls_quantity <= 0 
            THEN ABS(sls_sales) / NULLIF(ABS(sls_price), 0)
        WHEN ABS(ABS(sls_quantity) - (ABS(sls_sales) / NULLIF(ABS(sls_price), 0))) > 0 
            THEN sls_quantity
        ELSE ABS(sls_quantity)
    END AS sls_quantity_derived
    ,CASE   
        WHEN sls_price IS NULL OR sls_price <= 0 
            THEN ABS(sls_sales) / NULLIF(ABS(sls_quantity), 0)
        WHEN ABS(ABS(sls_price) - (ABS(sls_sales) / NULLIF(ABS(sls_quantity), 0))) > 0 
            THEN sls_price
        ELSE ABS(sls_price)
    END AS sls_price_derived
    
FROM [DataWarehouse].[bronze].[crm_sales_details]
WHERE sls_sales != sls_price * sls_quantity OR sls_sales <= 0 OR sls_sales IS NULL
    OR sls_price <= 0 OR sls_price IS NULL
    OR sls_quantity <= 0 OR sls_quantity IS NULL
ORDER BY sls_sales, sls_quantity, sls_price





