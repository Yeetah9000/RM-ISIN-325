/*
Routine 18 - Classify rentals with CASE
PURPOSE      : Classify every rental as Open, Overdue, Returned on Time or Returned Late.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : REFERENCE DATE = 2026-06-30. No return date: due before the reference date = Overdue, otherwise Open. Returned: on or before the due date = Returned on Time, otherwise Returned Late.
EXPECTED     : Open: 16, 18, 21. Overdue: 4, 12, 20. Returned Late: 2, 7, 10, 17. The other 11 rentals are Returned on Time.
CLEANUP      : None
*/
USE RentalLab;
GO

DECLARE @RefDate DATE = '2026-06-30';

SELECT  r.RentalID,
        c.FirstName + N' ' + c.LastName AS CustomerName,
        r.StartDate, r.DueDate, r.ReturnDate,
        CASE
            WHEN r.ReturnDate IS NULL AND r.DueDate < @RefDate THEN N'Overdue'
            WHEN r.ReturnDate IS NULL                          THEN N'Open'
            WHEN r.ReturnDate <= r.DueDate                     THEN N'Returned on Time'
            ELSE                                                    N'Returned Late'
        END AS RentalStatus
FROM    dbo.Rentals r, dbo.Customers c
WHERE   r.CustomerID = c.CustomerID
ORDER BY RentalStatus, r.RentalID;
GO
