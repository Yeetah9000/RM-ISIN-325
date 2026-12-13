/*
Routine 05 - Report overdue rentals
PURPOSE      : List unreturned rentals whose due date is before the fixed reference date, one row per item.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : REFERENCE DATE = 2026-06-30. Overdue = ReturnDate IS NULL AND DueDate < reference date. Days overdue = DATEDIFF(DAY, DueDate, reference date). Rentals 16 and 18 are open but due after the reference date, so they are excluded.
EXPECTED     : 6 rows: Johnson/Pressure Washer + PA Speaker System (due 2026-06-15, 15 days); Brown/Lawn Mower + Wood Chipper (due 2026-06-05, 25 days); Lee/Pressure Washer + Circular Saw (due 2026-06-18, 12 days).
CLEANUP      : None
*/
USE RentalLab;
GO

DECLARE @RefDate DATE = '2026-06-30';   -- fixed reference date for the whole assignment

SELECT  c.FirstName + N' ' + c.LastName      AS CustomerName,
        e.EquipmentName,
        r.DueDate,
        DATEDIFF(DAY, r.DueDate, @RefDate)   AS DaysOverdue
FROM    dbo.Rentals r, dbo.Customers c, dbo.RentalItems ri, dbo.Equipment e
WHERE   r.CustomerID  = c.CustomerID
  AND   r.RentalID    = ri.RentalID
  AND   ri.EquipmentID = e.EquipmentID
  AND   r.ReturnDate IS NULL
  AND   r.DueDate    < @RefDate
ORDER BY DaysOverdue DESC, CustomerName, e.EquipmentName;
