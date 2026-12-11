Create OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
    /*Clean data insert into the silver_layer.crm_cust_info table from bronze.crm_cust_info table after 
    performing data quality checks and data standardization and consistency (data normalization) 
    checks on the cst_marital_status and cst_gndr columns.*/
    BEGIN TRY
        SET @batch_start_time = GETDATE()   
        PRINT '=================================================='
        PRINT 'Loading Silver Layer'
        PRINT '=================================================='

        PRINT  CHAR(13) + CHAR(10);

        PRINT '--------------------------------------------------'
        PRINT 'Loading CRM Tables'
        PRINT '--------------------------------------------------'

        PRINT  CHAR(13) + CHAR(10);

        -- Loading Tables
        SET @start_time = GETDATE()
        PRINT '>> Truncating Table silver.crm_cust_info';
        Truncate TABLE silver.crm_cust_info;
        PRINT  CHAR(13) + CHAR(10);
        PRINT '>> Inserting Data Into: silver.crm_cust_info';
        INSERT INTO [silver].[crm_cust_info] (
            [cst_id]
            ,[cst_key]
            ,[cst_firstname]
            ,[cst_lastname]
            ,[cst_marital_status]
            ,[cst_gndr]
            ,[cst_create_date]
        )SELECT 
            [cst_id]
            ,[cst_key]
            ,[cst_firstname]
            ,[cst_lastname]
            ,[cst_marital_status]
            ,[cst_gndr]
            ,[cst_create_date]
        FROM (SELECT 
            [cst_id]
            ,[cst_key]
            ,TRIM([cst_firstname]) cst_firstname
            ,TRIM([cst_lastname]) cst_lastname
            ,CASE 
                WHEN TRIM(UPPER(cst_marital_status)) = 'M' THEN 'Married'
                WHEN TRIM(UPPER(cst_marital_status)) = 'S' THEN 'Single'
                ELSE 'n/a'
            END AS cst_marital_status
            ,CASE 
                    WHEN TRIM(UPPER(cst_gndr)) = 'F' THEN 'Female'
                    WHEN TRIM(UPPER(cst_gndr)) = 'M' THEN 'Male'
                    ELSE 'n/a'
                END AS cst_gndr
            ,[cst_create_date]
            ,ROW_NUMBER() OVER (PARTITION BY [cst_id] ORDER BY [cst_create_date] DESC) AS flag_last
        FROM [DataWarehouse].[bronze].[crm_cust_info]
        -- WHERE [cst_id] = 29466
        ) t  WHERE flag_last = 1 AND [cst_id] IS NOT NULL ;
        SET @end_time = GETDATE();
        PRINT 'Table Data Insertion Completed In :'+CAST(DATEDIFF(SECOND,@end_time, @start_time) AS VARCHAR)+' Seconds'
        PRINT '--------------------------------------------------------------------------'

        PRINT  CHAR(13) + CHAR(10);

        PRINT '>> Truncating Table silver.crm_prd_info';
        TRUNCATE TABLE [silver].[crm_prd_info];
        PRINT  CHAR(13) + CHAR(10);
        PRINT '>> Inserting Data into Table silver.crm_prd_info';
        INSERT INTO [silver].[crm_prd_info]
            ([prd_id]
            ,[prd_key]
            ,[cat_id]
            ,[prd_nm]
            ,[prd_cost]
            ,[prd_line]
            ,[prd_start_dt]
            ,[prd_end_dt])
        SELECT
            [prd_id]
            ,TRIM(SUBSTRING(prd_key, 7, LEN(prd_key))) prd_key -- deriving prd_key from source prd_key
            ,TRIM(REPLACE(SUBSTRING(prd_key,1,5),'-','_')) cat_id -- deriving cat_id from prd_key
            ,TRIM([prd_nm]) prd_nm
            ,COALESCE([prd_cost],0) prs_cost
            ,CASE TRIM(UPPER(prd_line))
                WHEN 'M' THEN 'Mountain'
                WHEN 'R' THEN 'Road'
                WHEN 'T' THEN 'Touring'
                WHEN 'S' THEN 'Other Sales'
                ELSE 'n/a'
            END AS prd_line
            ,CAST([prd_start_dt] AS DATE) prd_start_tm
            ,CAST(
                CAST(
                    LEAD(prd_start_dt) OVER (PARTITION BY TRIM(SUBSTRING(prd_key, 7, LEN(prd_key)))  ORDER BY prd_start_dt ASC) as DATETIME
                ) - 1 AS DATE
            ) AS prd_end_dt
        FROM [DataWarehouse].[bronze].[crm_prd_info]
        SET @end_time = GETDATE();
        PRINT 'Table Data Insertion Completed In :'+CAST(DATEDIFF(SECOND,@end_time, @start_time) AS VARCHAR)+' Seconds'
        PRINT '--------------------------------------------------------------------------'
        PRINT  CHAR(13) + CHAR(10);

        PRINT '>> Truncating Table silver.crm_sales_details';
        TRUNCATE TABLE [silver].[crm_sales_details];
        PRINT  CHAR(13) + CHAR(10);
        PRINT '>> Inserting data into Table silver.crm_sales_details';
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
        SET @end_time = GETDATE();
        PRINT 'Table Data Insertion Completed In :'+CAST(DATEDIFF(SECOND,@end_time, @start_time) AS VARCHAR)+' Seconds'
        PRINT '--------------------------------------------------------------------------'
        PRINT  CHAR(13) + CHAR(10);

        PRINT '>> Truncating Table silver.erp_cust_az12';
        TRUNCATE Table silver.erp_cust_az12;
        PRINT  CHAR(13) + CHAR(10);
        PRINT '>> Inserting data into Table silver.erp_custaz12';
        INSERT INTO silver.erp_cust_az12
        (
            cid
            ,bdate
            ,gen
        )

        SELECT TOP (1000)
            CASE 
                WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
                ELSE cid
            END as cid
            ,CASE
                WHEN bdate > GETDATE() THEN NULL
                ELSE bdate
            END AS bdate
            ,CASE  
                WHEN SUBSTRING(UPPER(trim(gen)),0, cast(LEN(trim(gen)) as int)) = 'F' THEN 'Female'
                WHEN SUBSTRING(UPPER(trim(gen)),0, cast(LEN(trim(gen)) as INT)) = 'M' THEN 'Male'
                WHEN LEN(SUBSTRING(UPPER(trim(gen)),0, cast(LEN(trim(gen)) as INT))) = 0 THEN 'n/a'
                WHEN gen IS NULL THEN 'n/a'
                ELSE SUBSTRING(trim(gen),0, cast(LEN(trim(gen)) as INT))
            END as gen
        FROM [DataWarehouse].[bronze].[erp_cust_az12];
        SET @end_time = GETDATE();
        PRINT 'Table Data Insertion Completed In :'+CAST(DATEDIFF(SECOND,@end_time, @start_time) AS VARCHAR)+' Seconds'
        PRINT '--------------------------------------------------------------------------'
        PRINT  CHAR(13) + CHAR(10);

        PRINT '>> Truncating Table silver.erp_loc_a101';
        TRUNCATE Table [silver].erp_loc_a101;
        PRINT  CHAR(13) + CHAR(10);
        PRINT '>> Inserting data into Table silver.erp_loc_a101';
        INSERT INTO silver.erp_loc_a101 
            (
                cid
                ,cntry
            )
        SELECT  
            REPLACE(cid, '-', '' ) cid
            ,CASE SUBSTRING(TRIM(cntry),0,LEN(TRIM(cntry)))
                WHEN 'US'  THEN 'United State'
                WHEN 'DE' THEN 'Germany'
                WHEN 'USA' THEN 'United State'
                WHEN '' THEN 'n/a'
                WHEN NULL THEN 'n/a'
                ELSE SUBSTRING(TRIM(cntry),0,LEN(TRIM(cntry)))
            END cntry -- Normalize and Handle missing or blank country 
        FROM [DataWarehouse].[bronze].[erp_loc_a101];
        SET @end_time = GETDATE();
        PRINT 'Table Data Insertion Completed In :'+CAST(DATEDIFF(SECOND,@end_time, @start_time) AS VARCHAR)+' Seconds'
        PRINT '--------------------------------------------------------------------------';
        PRINT  CHAR(13) + CHAR(10);

        PRINT '>> Truncating Table silver.erp_px_cat_g1v2';
        TRUNCATE TABLE silver.erp_px_cat_g1v2;
        PRINT  CHAR(13) + CHAR(10);
        PRINT '>> Inserting data into Table silver.erp_px_cat_g1v2';
        INSERT INTO silver.erp_px_cat_g1v2
            (
                id
                ,cat
                ,subcat
                ,maintenance
            )
        SELECT
            TRIM([id])
            ,TRIM([cat])
            ,TRIM([subcat])
            ,CASE SUBSTRING(Trim([maintenance]), 0, LEN(TRIM(maintenance)))
                WHEN 'Ye' THEN 'Yes'
                ELSE SUBSTRING(Trim([maintenance]), 0, LEN(TRIM(maintenance)))
            END maintenance
        FROM [DataWarehouse].[bronze].[erp_px_cat_g1v2];
        SET @end_time = GETDATE();
        PRINT 'Table Data Insertion Completed In :'+CAST(DATEDIFF(SECOND,@end_time, @start_time) AS VARCHAR)+' Seconds'
        PRINT '--------------------------------------------------------------------------'
        Print   CHAR(13) + CHAR(10);

        SET @batch_end_time = GETDATE() 
        PRINT 'Tables Total Load Time is :'+CAST(DATEDIFF(SECOND,@batch_end_time, @batch_start_time) AS VARCHAR)+' Seconds'
        PRINT '--------------------------------------------------------------------------';
    END TRY
    BEGIN CATCH
        PRINT '=========================================='
        PRINT 'ERROR OCCURRED DURING SILVER LAYER LOADING'
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS nvarchar(20));
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS nvarchar(20));
    END CATCH
END
GO