-- ============================================
-- Fichier : 05_load_gold_data.sql
-- Couche  : GOLD — chargement initial
-- Ordre   : DimDate→Shift→Dept→Employee→Fact
-- ============================================

USE DW_HR_AdventureWorks;
GO

-- DimDate : charger seulement si vide
IF NOT EXISTS (SELECT 1 FROM gold.DimDate)
BEGIN
    DECLARE @DateDebut DATE = '2000-01-01';
    DECLARE @DateFin   DATE = '2030-12-31';
    WITH DatesCTE AS (
        SELECT @DateDebut AS d
        UNION ALL
        SELECT DATEADD(DAY,1,d) FROM DatesCTE WHERE d < @DateFin
    )
    INSERT INTO gold.DimDate
    SELECT
        CAST(FORMAT(d,'yyyyMMdd') AS INT), d,
        YEAR(d), DATEPART(QUARTER,d),
        'Q'+CAST(DATEPART(QUARTER,d) AS CHAR(1)),
        MONTH(d), DATENAME(MONTH,d), DATEPART(WEEK,d),
        DAY(d), DATENAME(WEEKDAY,d),
        CASE WHEN DATEPART(WEEKDAY,d) IN(1,7) THEN 1 ELSE 0 END,
        CASE WHEN DATEPART(WEEKDAY,d) IN(1,7) THEN 0 ELSE 1 END,
        CAST(FORMAT(d,'yyyyMM') AS INT)
    FROM DatesCTE OPTION(MAXRECURSION 0);
    PRINT 'DimDate chargée.';
END
ELSE PRINT 'DimDate déjà chargée — ignoré.';
GO

-- DimShift
IF NOT EXISTS (SELECT 1 FROM gold.DimShift)
BEGIN
    INSERT INTO gold.DimShift(ShiftID,NomHoraire,HeureDebut,HeureFin)
    SELECT ShiftID,Name,StartTime,EndTime
    FROM AdventureWorks2022.HumanResources.Shift;
    PRINT 'DimShift chargée.';
END
ELSE PRINT 'DimShift déjà chargée — ignoré.';
GO

-- DimDepartment
IF NOT EXISTS (SELECT 1 FROM gold.DimDepartment)
BEGIN
    INSERT INTO gold.DimDepartment(DepartmentID,NomDepartement,GroupeName)
    SELECT DepartmentID,Name,GroupName
    FROM AdventureWorks2022.HumanResources.Department;
    PRINT 'DimDepartment chargée.';
END
ELSE PRINT 'DimDepartment déjà chargée — ignoré.';
GO

-- DimEmployee (Nom=LastName, Prenom=FirstName)
IF NOT EXISTS (SELECT 1 FROM gold.DimEmployee)
BEGIN
    INSERT INTO gold.DimEmployee
        (BusinessEntityID,NationalIDNumber,Nom,Prenom,
         JobTitle,Genre,StatutMarital,DateEmbauche)
    SELECT
        e.BusinessEntityID, e.NationalIDNumber,
        p.LastName,   -- Nom de famille
        p.FirstName,  -- Prénom
        e.JobTitle, e.Gender, e.MaritalStatus, e.HireDate
    FROM AdventureWorks2022.HumanResources.Employee e
    JOIN AdventureWorks2022.Person.Person p
        ON e.BusinessEntityID = p.BusinessEntityID;
    PRINT 'DimEmployee chargée.';
END
ELSE PRINT 'DimEmployee déjà chargée — ignoré.';
GO

-- FactPayHistory
IF NOT EXISTS (SELECT 1 FROM gold.FactPayHistory)
BEGIN
    INSERT INTO gold.FactPayHistory
        (EmployeeKey,DepartmentKey,ShiftKey,DateKey,Rate,PayFrequency)
    SELECT
        de.EmployeeKey, dd.DepartmentKey, ds.ShiftKey,
        dm.DateKey, ph.Rate, ph.PayFrequency
    FROM AdventureWorks2022.HumanResources.EmployeePayHistory ph
    JOIN AdventureWorks2022.HumanResources.EmployeeDepartmentHistory edh
        ON  edh.BusinessEntityID = ph.BusinessEntityID
        AND ph.RateChangeDate BETWEEN edh.StartDate
                              AND ISNULL(edh.EndDate,'9999-12-31')
    JOIN gold.DimEmployee   de ON de.BusinessEntityID = ph.BusinessEntityID
                               AND de.EstCourant = 1
    JOIN gold.DimDepartment dd ON dd.DepartmentID = edh.DepartmentID
    JOIN gold.DimShift      ds ON ds.ShiftID = edh.ShiftID
    JOIN gold.DimDate       dm ON dm.DateKey =
        CAST(FORMAT(ph.RateChangeDate,'yyyyMMdd') AS INT);
    PRINT 'FactPayHistory chargée.';
END
ELSE PRINT 'FactPayHistory déjà chargée — ignoré.';
GO

-- Vérification finale
SELECT 'DimDate'        AS [Table], COUNT(*) AS [Lignes] FROM gold.DimDate        UNION ALL
SELECT 'DimShift',               COUNT(*) FROM gold.DimShift                      UNION ALL
SELECT 'DimDepartment',          COUNT(*) FROM gold.DimDepartment                 UNION ALL
SELECT 'DimEmployee',            COUNT(*) FROM gold.DimEmployee                   UNION ALL
SELECT 'FactPayHistory',         COUNT(*) FROM gold.FactPayHistory;