use DataWarehouse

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
        WHEN UPPER(trim(gen)) IN ('F', 'FEMALE') THEN 'Female'
        WHEN UPPER(trim(gen)) IN ('M', 'MALE') THEN 'Male'
        ELSE 'n/a'
    END as gen
FROM [DataWarehouse].[bronze].[erp_cust_az12];


SELECT TOP (1000) [cst_id]
      ,[cst_key]
      ,[cst_firstname]
      ,[cst_lastname]
      ,[cst_marital_status]
      ,[cst_gndr]
      ,[cst_create_date]
FROM [DataWarehouse].[bronze].[crm_cust_info]

select 
    gen
    ,CASE   
        WHEN UPPER(trim(gen)) IN ('F', 'FEMALE') THEN 'Female'
        WHEN UPPER(trim(gen)) IN ('M', 'MALE') THEN 'Male'
        ELSE 'n/a'
    END as gen
FROM [DataWarehouse].[bronze].[erp_cust_az12];
