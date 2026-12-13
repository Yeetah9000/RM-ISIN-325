/* 
Routine 10 - Highest-earning equipment
PURPOSE      : Top three equipment items by total agreed rental charges.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Ties are broken by EquipmentName then EquipmentID.
EXPECTED     : PA Speaker System (Audio Visual, 4 appearances, 1215.00); Pop-up Tent (Party Supplies, 4, 560.00); Pressure Washer (Power Tools, 3, 520.00).
CLEANUP      : None
*/
USE RentalLab;
GO

SELECT TOP (3)
        e.EquipmentName,
        ec.CategoryName,
        COUNT(*)            AS RentalAppearances,
        SUM(x.AgreedCharge) AS TotalCharges
FROM    dbo.vw_RentalItemCharges x, dbo.Equipment e, dbo.EquipmentCategories ec
WHERE   x.EquipmentID = e.EquipmentID
  AND   e.CategoryID  = ec.CategoryID
GROUP BY e.EquipmentID, e.EquipmentName, ec.CategoryName
ORDER BY SUM(x.AgreedCharge) DESC, e.EquipmentName ASC, e.EquipmentID ASC;
