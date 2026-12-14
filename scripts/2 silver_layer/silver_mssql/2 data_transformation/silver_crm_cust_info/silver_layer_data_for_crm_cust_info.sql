use DataWarehouse;

Truncate TABLE silver.crm_cust_info
/*Clean data insert into the silver_layer.crm_cust_info table from bronze.crm_cust_info table after 
performing data quality checks and data standardization and consistency (data normalization) 
checks on the cst_marital_status and cst_gndr columns.*/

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

