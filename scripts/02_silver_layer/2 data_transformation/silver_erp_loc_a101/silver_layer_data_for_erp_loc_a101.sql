USE DataWarehouse

TRUNCATE Table [silver].erp_loc_a101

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
FROM [DataWarehouse].[bronze].[erp_loc_a101]