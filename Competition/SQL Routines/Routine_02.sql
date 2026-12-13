/*
Routine 02 - Summarize rentals by customer
PURPOSE      : One statement showing each customer's rental count and total agreed charges.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql, dbo.vw_RentalItemCharges
ASSUMPTIONS  : Charges come from dbo.vw_RentalItemCharges. Counts use COUNT(*) on Rentals, so a rental with many items is counted once.
EXPECTED     : 12 rows. Johnson 4/890.00, Smith 3/606.00, Gomez 2/597.00, Lee 2/374.00, Brown 3/1221.00, Miller 1/171.00, Wilson 2/1042.00, Davis 1/120.00, Clark 1/200.00, Turner 1/15.00, Young 0/0.00, Walker 0/0.00.
CLEANUP      : None
*/
USE RentalLab;
GO

SELECT  c.FirstName + N' ' + c.LastName AS CustomerName,
        (SELECT COUNT(*)
           FROM dbo.Rentals r
          WHERE r.CustomerID = c.CustomerID)                          AS RentalCount,
        (SELECT ISNULL(SUM(x.AgreedCharge), 0)
           FROM dbo.vw_RentalItemCharges x
          WHERE x.CustomerID = c.CustomerID)                          AS TotalAgreedCharges
FROM    dbo.Customers c
ORDER BY c.CustomerID;
