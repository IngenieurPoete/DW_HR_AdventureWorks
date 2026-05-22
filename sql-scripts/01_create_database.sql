
-- PROJET DW RH AdventureWorks2022
-- Fichier : 01_create_database.sql
-- Role    : Création base + schémas Medallion


USE master;
GO

-- Créer la base seulement si elle n'existe pas
IF NOT EXISTS (
    SELECT name FROM sys.databases
    WHERE name = 'DW_HR_AdventureWorks'
)
BEGIN
    CREATE DATABASE DW_HR_AdventureWorks;
    PRINT 'Base DW_HR_AdventureWorks créée.';
END
ELSE
    PRINT 'Base DW_HR_AdventureWorks existe déjà — ignoré.';
GO

USE DW_HR_AdventureWorks;
GO

-- Créer les schémas seulement s'ils n'existent pas
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'bronze')
    EXEC('CREATE SCHEMA bronze');
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'silver')
    EXEC('CREATE SCHEMA silver');
GO
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'gold')
    EXEC('CREATE SCHEMA gold');
GO

PRINT 'Schémas bronze/silver/gold vérifiés.';