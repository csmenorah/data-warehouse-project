USE DataWarehouse

Insert into [DataWarehouse].[silver].[crm_sales_details]
(
    [sls_ord_num]
    ,[sls_prd_key]
    ,[sls_cust_id]
    ,[sls_order_dt]
    ,[sls_ship_dt]
    ,[sls_due_dt]
    ,[sls_sales]
    ,[sls_quantity]
    ,[sls_price]
)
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
    ,CASE 
        WHEN sls_sales IS NULL OR sls_sales <= 0  OR ABS(sls_sales) != ABS(sls_price) * ABS(sls_quantity)
            THEN ABS(sls_price) * ABS(sls_quantity)
        WHEN ABS(ABS(sls_sales) - (ABS(sls_price) * ABS(sls_quantity))) > 0
            THEN sls_sales
        ELSE ABS(sls_sales)
    END AS sls_sales
    ,CASE
        WHEN sls_quantity IS NULL OR sls_quantity <= 0 
            THEN ABS(sls_sales) / NULLIF(ABS(sls_price), 0)
        WHEN ABS(ABS(sls_quantity) - (ABS(sls_sales) / NULLIF(ABS(sls_price), 0))) > 0 
            THEN sls_quantity
        ELSE ABS(sls_quantity)
    END AS sls_quantity
    ,CASE   
        WHEN sls_price IS NULL OR sls_price <= 0 
            THEN ABS(sls_sales) / NULLIF(ABS(sls_quantity), 0)
        WHEN ABS(ABS(sls_price) - (ABS(sls_sales) / NULLIF(ABS(sls_quantity), 0))) > 0 
            THEN sls_price
        ELSE ABS(sls_price)
    END AS sls_price
FROM [DataWarehouse].[bronze].[crm_sales_details]