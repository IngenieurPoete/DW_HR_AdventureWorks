-- ============================================
-- Fichier : 03_create_silver_tables.sql
-- Couche  : SILVER — données nettoyées
-- ============================================

USE DW_HR_AdventureWorks;
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='silver' AND t.name='ODS_Employee')
BEGIN
    CREATE TABLE silver.ODS_Employee (
        BusinessEntityID  INT           NOT NULL PRIMARY KEY,
        NationalIDNumber  NVARCHAR(15)  NOT NULL,
        Nom               NVARCHAR(50)  NOT NULL,
        Prenom            NVARCHAR(50)  NOT NULL,
        JobTitle          NVARCHAR(50)  NOT NULL,
        Genre             NCHAR(1)      NOT NULL,
        StatutMarital     NCHAR(1)      NOT NULL,
        DateEmbauche      DATE          NOT NULL,
        DateMAJ           DATETIME      DEFAULT GETDATE()
    );
    PRINT 'silver.ODS_Employee créée.';
END
ELSE PRINT 'silver.ODS_Employee existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='silver' AND t.name='ODS_PayHistory')
BEGIN
    CREATE TABLE silver.ODS_PayHistory (
        BusinessEntityID  INT      NOT NULL,
        RateChangeDate    DATE     NOT NULL,
        Rate              MONEY    NOT NULL,
        PayFrequency      TINYINT  NOT NULL,
        PRIMARY KEY (BusinessEntityID, RateChangeDate)
    );
    PRINT 'silver.ODS_PayHistory créée.';
END
ELSE PRINT 'silver.ODS_PayHistory existe déjà — ignoré.';
GO