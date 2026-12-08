-- Script Purpose:
-- Creates a database named "DataWarehouse" after checking whether it already exists.
-- The script then creates the "bronze", "silver", and "gold" schemas.
--
-- Warning:
-- Running this script permanently deletes all data in the existing "DataWarehouse" database.
-- Ensure that a backup exists before proceeding.

USE master;
GO

-- Drop and recreate the "DataWarehouse" database.
IF EXISTS
(
    SELECT 1
    FROM sys.databases
    WHERE name = 'DataWarehouse'
)
BEGIN
    ALTER DATABASE DataWarehouse
    SET SINGLE_USER
    WITH ROLLBACK IMMEDIATE;

    DROP DATABASE DataWarehouse;
END;
GO

-- Create the "DataWarehouse" database.
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

-- Create the bronze, silver, and gold schemas.
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO