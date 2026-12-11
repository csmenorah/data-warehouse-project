Use DataWarehouse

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
FROM [DataWarehouse].[bronze].[erp_cust_az12]