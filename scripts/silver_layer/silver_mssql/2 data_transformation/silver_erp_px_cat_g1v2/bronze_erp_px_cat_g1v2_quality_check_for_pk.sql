SELECT [prd_id]
      ,[prd_key]
      ,[cat_id]
      ,[prd_nm]
      ,[prd_cost]
      ,[prd_line]
      ,[prd_start_dt]
      ,[prd_end_dt]
      ,[dwh_create_date]
  FROM [DataWarehouse].[silver].[crm_prd_info]

  SELECT
    [id]
    ,[cat]
    ,[subcat]
    ,CASE SUBSTRING([maintenance], 0, LEN(maintenance))
        WHEN 'Ye' THEN 'Yes'
        ELSE SUBSTRING([maintenance], 0, LEN(maintenance))
    END maintenance
  FROM [DataWarehouse].[bronze].[erp_px_cat_g1v2]
  WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)

SELECT DISTINCT
    CASE SUBSTRING(Trim([maintenance]), 0, LEN(TRIM(maintenance)))
        WHEN 'Ye' THEN 'Yes'
        ELSE SUBSTRING(Trim([maintenance]), 0, LEN(TRIM(maintenance)))
    END maintenance
  FROM [DataWarehouse].[bronze].[erp_px_cat_g1v2]