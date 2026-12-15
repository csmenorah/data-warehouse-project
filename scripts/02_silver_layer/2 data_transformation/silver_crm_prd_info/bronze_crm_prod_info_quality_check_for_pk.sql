use DataWarehouse;

SELECT TOP (1000) 
    [prd_id]
    ,[prd_key]
    ,[prd_nm]
    ,[prd_cost]
    ,[prd_line]
    ,[prd_start_dt]
    ,[prd_end_dt]
FROM [DataWarehouse].[bronze].[crm_prd_info]

-- Check for Nulls or Duplicate in Primary Key
-- Expectation: No Result

Select 
    prd_id, 
    COUNT(*) AS DuplicateCount
FROM [DataWarehouse].[bronze].[crm_prd_info]
GROUP BY prd_id
 HAVING COUNT(*) > 1 OR prd_id IS NULL