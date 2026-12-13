/*
Routine 06 - Identify repeat customers
PURPOSE      : Show customers with at least three separate rentals, with rental counts and total agreed charges.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Uses GROUP BY and HAVING. COUNT(DISTINCT RentalID) counts each rental once even though the view has one row per item. SUM runs over item rows, so charges are not duplicated.
EXPECTED     : 3 rows: Alice Johnson 4 / 890.00; Emma Brown 3 / 1221.00; Brian Smith 3 / 606.00.
CLEANUP      : None
*/
USE RentalLab;
GO

SELECT  c.FirstName + N' ' + c.LastName   AS CustomerName,
        COUNT(DISTINCT x.RentalID)        AS RentalCount,
        SUM(x.AgreedCharge)               AS TotalAgreedCharges
FROM    dbo.Customers c, dbo.vw_RentalItemCharges x
WHERE   c.CustomerID = x.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName
HAVING  COUNT(DISTINCT x.RentalID) >= 3
ORDER BY TotalAgreedCharges DESC;
