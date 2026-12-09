use DataWarehouse;
SELECT TOP (1000) [cst_id]
      ,[cst_key]
      ,[cst_firstname]
      ,[cst_lastname]
      ,[cst_marital_status]
      ,[cst_gndr]
      ,[cst_create_date]
  FROM [DataWarehouse].[bronze].[crm_cust_info];

-- Check for Nulls or Duplicate in Primary Key
-- Expectation: No Result

  SELECT 
    [cst_id], 
    count(*) as column_count
  FROM [bronze].[crm_cust_info] 
  GROUP by [cst_id] 
  HAVING COUNT(*) > 1 OR [cst_id] IS NULL;