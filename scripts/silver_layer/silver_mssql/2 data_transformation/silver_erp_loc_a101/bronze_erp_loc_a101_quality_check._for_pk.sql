USE DataWarehouse

SELECT 
    [cst_key] 
FROM [DataWarehouse].[bronze].[crm_cust_info]

SELECT 
    REPLACE(cid, '-', '' ) cid
FROM [bronze].[erp_loc_a101]
where REPLACE(cid, '-','') NOT IN (SELECT cst_key FROM silver.crm_cust_info)

SELECT DISTINCT
    cntry
    ,CASE SUBSTRING(TRIM(cntry),0,LEN(TRIM(cntry)))
        WHEN 'US'  THEN 'United State'
        WHEN 'DE' THEN 'Germany'
        WHEN 'USA' THEN 'United State'
        WHEN '' THEN 'n/a'
        WHEN NULL THEN 'n/a'
        ELSE SUBSTRING(TRIM(cntry),0,LEN(TRIM(cntry)))
    END cntry -- Normalize and Handle missing or blank country 
FROM bronze.erp_loc_a101