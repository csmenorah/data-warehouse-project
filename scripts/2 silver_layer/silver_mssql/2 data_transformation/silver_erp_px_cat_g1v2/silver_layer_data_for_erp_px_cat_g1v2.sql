USE DataWarehouse

TRUNCATE TABLE silver.erp_px_cat_g1v2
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
  FROM [DataWarehouse].[bronze].[erp_px_cat_g1v2]