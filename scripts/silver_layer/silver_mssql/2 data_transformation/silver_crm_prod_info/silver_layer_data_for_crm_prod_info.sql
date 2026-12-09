use DataWarehouse;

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
ORDER BY prd_id