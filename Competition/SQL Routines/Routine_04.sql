/*
Routine 04 - Summarize equipment categories
PURPOSE      : Show each category's equipment count and average CURRENT daily rate, highest average first.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Correlated subqueries keep categories that have no equipment (count 0, NULL average, sorted last). Average cast to DECIMAL(10,2).
EXPECTED     : 4 rows: Lawn and Garden 4/37.25, Power Tools 4/36.25, Audio Visual 4/30.00, Party Supplies 4/26.50.
CLEANUP      : None
*/
USE RentalLab;
GO

SELECT  ec.CategoryName,
        (SELECT COUNT(*) FROM dbo.Equipment e WHERE e.CategoryID = ec.CategoryID) AS EquipmentCount,
        (SELECT CAST(AVG(e.DailyRate) AS DECIMAL(10,2))
           FROM dbo.Equipment e WHERE e.CategoryID = ec.CategoryID)               AS AvgDailyRate
FROM    dbo.EquipmentCategories ec
ORDER BY AvgDailyRate DESC, ec.CategoryName;
