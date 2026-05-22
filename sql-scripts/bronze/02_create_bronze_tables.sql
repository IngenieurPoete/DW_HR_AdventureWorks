-- ============================================
-- Fichier : 02_create_bronze_tables.sql
-- Couche  : BRONZE — copie brute source
-- ============================================

USE DW_HR_AdventureWorks;
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='bronze' AND t.name='StgEmployee')
BEGIN
    CREATE TABLE bronze.StgEmployee (
        BusinessEntityID  INT           NOT NULL,
        NationalIDNumber  NVARCHAR(15)  NOT NULL,
        LoginID           NVARCHAR(256) NOT NULL,
        JobTitle          NVARCHAR(50)  NOT NULL,
        HireDate          DATE          NOT NULL,
        Gender            NCHAR(1)      NOT NULL,
        MaritalStatus     NCHAR(1)      NOT NULL,
        DateChargement    DATETIME      DEFAULT GETDATE()
    );
    PRINT 'bronze.StgEmployee créée.';
END
ELSE PRINT 'bronze.StgEmployee existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='bronze' AND t.name='StgPayHistory')
BEGIN
    CREATE TABLE bronze.StgPayHistory (
        BusinessEntityID  INT      NOT NULL,
        RateChangeDate    DATE     NOT NULL,
        Rate              MONEY    NOT NULL,
        PayFrequency      TINYINT  NOT NULL,
        DateChargement    DATETIME DEFAULT GETDATE()
    );
    PRINT 'bronze.StgPayHistory créée.';
END
ELSE PRINT 'bronze.StgPayHistory existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='bronze' AND t.name='StgDepartment')
BEGIN
    CREATE TABLE bronze.StgDepartment (
        DepartmentID   SMALLINT      NOT NULL,
        Name           NVARCHAR(50)  NOT NULL,
        GroupName      NVARCHAR(50)  NOT NULL,
        DateChargement DATETIME      DEFAULT GETDATE()
    );
    PRINT 'bronze.StgDepartment créée.';
END
ELSE PRINT 'bronze.StgDepartment existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='bronze' AND t.name='StgShift')
BEGIN
    CREATE TABLE bronze.StgShift (
        ShiftID        TINYINT       NOT NULL,
        Name           NVARCHAR(50)  NOT NULL,
        StartTime      TIME          NOT NULL,
        EndTime        TIME          NOT NULL,
        DateChargement DATETIME      DEFAULT GETDATE()
    );
    PRINT 'bronze.StgShift créée.';
END
ELSE PRINT 'bronze.StgShift existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='bronze' AND t.name='StgEmployeeDeptHistory')
BEGIN
    CREATE TABLE bronze.StgEmployeeDeptHistory (
        BusinessEntityID  INT       NOT NULL,
        DepartmentID      SMALLINT  NOT NULL,
        ShiftID           TINYINT   NOT NULL,
        StartDate         DATE      NOT NULL,
        EndDate           DATE      NULL,
        DateChargement    DATETIME  DEFAULT GETDATE()
    );
    PRINT 'bronze.StgEmployeeDeptHistory créée.';
END
ELSE PRINT 'bronze.StgEmployeeDeptHistory existe déjà — ignoré.';
GO