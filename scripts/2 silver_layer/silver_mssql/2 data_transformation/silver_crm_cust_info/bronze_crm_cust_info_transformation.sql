use DataWarehouse;


SELECT 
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

-- Elemenate duplicates primary keys by taking the most rescent updated data using customer creation date (cst_create_date).
SELECT * 
FROM (SELECT [cst_id]
      ,[cst_key]
      ,[cst_firstname]
      ,[cst_lastname]
      ,[cst_marital_status]
      ,[cst_gndr]
      ,[cst_create_date]
      ,ROW_NUMBER() OVER (PARTITION BY [cst_id] ORDER BY [cst_create_date] DESC) AS flag_last
  FROM [DataWarehouse].[bronze].[crm_cust_info]
  -- WHERE [cst_id] = 29466
) t  WHERE flag_last = 1 AND [cst_id] IS NOT NULL


-- Checking for unwanted spaces in the cst_firstname and cst_lastname columns
SELECT 
    [cst_firstname], 
    [cst_lastname]
FROM [bronze].[crm_cust_info]
WHERE [cst_firstname] != TRIM([cst_firstname]) OR [cst_lastname] != TRIM([cst_lastname])


-- Data Standardization and Consistency (data normalization) Check and fix for cst_marital_status and cst_gndr columns
SELECT DISTINCT 
    CASE 
        WHEN TRIM(UPPER(cst_marital_status)) = 'M' THEN 'Married'
        WHEN TRIM(UPPER(cst_marital_status)) = 'S' THEN 'Single'
        ELSE 'n/a'
    END AS cst_marital_status_std
    ,CASE 
        WHEN TRIM(UPPER(cst_gndr)) = 'F' THEN 'Female'
        WHEN TRIM(UPPER(cst_gndr)) = 'M' THEN 'Male'
        ELSE 'n/a'
    END AS cst_gndr_std
FROM [bronze].[crm_cust_info] -- Expectation: No Result


