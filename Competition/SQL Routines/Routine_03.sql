/*
Routine 03 - Equipment that has never been rented
PURPOSE      : List equipment that never appears in RentalItems, with category and current daily rate.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : NOT EXISTS is used because it handles NULLs safely.
EXPECTED     : 3 rows: Jackhammer (Power Tools, 75.00), Leaf Blower (Lawn and Garden, 14.00), Chocolate Fountain (Party Supplies, 32.00).
CLEANUP      : None
*/
USE RentalLab;
GO

SELECT  e.EquipmentName, ec.CategoryName, e.DailyRate
FROM    dbo.Equipment e, dbo.EquipmentCategories ec
WHERE   e.CategoryID = ec.CategoryID
  AND   NOT EXISTS (SELECT 1 FROM dbo.RentalItems ri WHERE ri.EquipmentID = e.EquipmentID)
ORDER BY ec.CategoryName, e.EquipmentName;
