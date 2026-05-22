
-- Fichier : 04_create_gold_tables.sql
-- Couche  : GOLD — schéma étoile final


USE DW_HR_AdventureWorks;
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='gold' AND t.name='DimDate')
BEGIN
    CREATE TABLE gold.DimDate (
        DateKey         INT          NOT NULL PRIMARY KEY,
        DateComplete    DATE         NOT NULL,
        Annee           SMALLINT     NOT NULL,
        Trimestre       TINYINT      NOT NULL,
        NomTrimestre    CHAR(2)      NOT NULL,
        Mois            TINYINT      NOT NULL,
        NomMois         NVARCHAR(12) NOT NULL,
        NumSemaine      TINYINT      NOT NULL,
        JourDuMois      TINYINT      NOT NULL,
        NomJour         NVARCHAR(12) NOT NULL,
        EstWeekend      BIT          NOT NULL,
        EstJourOuvrable BIT          NOT NULL,
        AnneeMois       INT          NOT NULL
    );
    PRINT 'gold.DimDate créée.';
END
ELSE PRINT 'gold.DimDate existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='gold' AND t.name='DimShift')
BEGIN
    CREATE TABLE gold.DimShift (
        ShiftKey    INT IDENTITY(1,1) PRIMARY KEY,
        ShiftID     TINYINT       NOT NULL,
        NomHoraire  NVARCHAR(50)  NOT NULL,
        HeureDebut  TIME          NOT NULL,
        HeureFin    TIME          NOT NULL
    );
    PRINT 'gold.DimShift créée.';
END
ELSE PRINT 'gold.DimShift existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='gold' AND t.name='DimDepartment')
BEGIN
    CREATE TABLE gold.DimDepartment (
        DepartmentKey  INT IDENTITY(1,1) PRIMARY KEY,
        DepartmentID   SMALLINT      NOT NULL,
        NomDepartement NVARCHAR(50)  NOT NULL,
        GroupeName     NVARCHAR(50)  NOT NULL
    );
    PRINT 'gold.DimDepartment créée.';
END
ELSE PRINT 'gold.DimDepartment existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='gold' AND t.name='DimEmployee')
BEGIN
    CREATE TABLE gold.DimEmployee (
        EmployeeKey      INT IDENTITY(1,1) PRIMARY KEY,
        BusinessEntityID INT           NOT NULL,
        NationalIDNumber NVARCHAR(15)  NOT NULL,
        Nom              NVARCHAR(50)  NOT NULL,
        Prenom           NVARCHAR(50)  NOT NULL,
        JobTitle         NVARCHAR(50)  NOT NULL,
        Genre            NCHAR(1)      NOT NULL,
        StatutMarital    NCHAR(1)      NOT NULL,
        DateEmbauche     DATE          NOT NULL,
        DateDebut        DATE          NOT NULL DEFAULT GETDATE(),
        DateFin          DATE          NULL,
        EstCourant       BIT           NOT NULL DEFAULT 1
    );
    PRINT 'gold.DimEmployee créée.';
END
ELSE PRINT 'gold.DimEmployee existe déjà — ignoré.';
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables t
    JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name='gold' AND t.name='FactPayHistory')
BEGIN
    CREATE TABLE gold.FactPayHistory (
        FactKey       INT IDENTITY(1,1) PRIMARY KEY,
        EmployeeKey   INT     NOT NULL REFERENCES gold.DimEmployee(EmployeeKey),
        DepartmentKey INT     NOT NULL REFERENCES gold.DimDepartment(DepartmentKey),
        ShiftKey      INT     NOT NULL REFERENCES gold.DimShift(ShiftKey),
        DateKey       INT     NOT NULL REFERENCES gold.DimDate(DateKey),
        Rate          MONEY   NOT NULL,
        PayFrequency  TINYINT NOT NULL
    );
    PRINT 'gold.FactPayHistory créée.';
END
ELSE PRINT 'gold.FactPayHistory existe déjà — ignoré.';
GO