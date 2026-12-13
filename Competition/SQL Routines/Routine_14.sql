/*
Routine 14 - Parameterized stored procedure: customer rental history
PURPOSE      : dbo.usp_GetCustomerRentalHistory takes a customer ID and returns that customer's rental history.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Returns one row per rental item. A customer with no rentals returns an empty result. A customer that does not exist returns a one-row message.
EXPECTED     : Customer 1 returns 9 item rows. Customer 11 returns 0 rows. Customer 999 returns the message 'Customer 999 does not exist.'
CLEANUP      : DROP PROCEDURE dbo.usp_GetCustomerRentalHistory (commented at the end).
*/
USE RentalLab;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetCustomerRentalHistory
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerID = @CustomerID)
    BEGIN
        SELECT CONCAT(N'Customer ', @CustomerID, N' does not exist.') AS Message;
        RETURN 1;
    END;

    SELECT  c.CustomerID,
            c.FirstName + N' ' + c.LastName AS CustomerName,
            x.RentalID, x.StartDate, x.DueDate, x.ReturnDate,
            e.EquipmentName, x.AgreedDailyRate, x.BillableDays, x.AgreedCharge
    FROM    dbo.Customers c, dbo.vw_RentalItemCharges x, dbo.Equipment e
    WHERE   c.CustomerID  = x.CustomerID
      AND   x.EquipmentID = e.EquipmentID
      AND   c.CustomerID  = @CustomerID
    ORDER BY x.StartDate, x.RentalID, e.EquipmentName;

    RETURN 0;
END;
GO

PRINT 'Valid customer with rentals (1)';
EXEC dbo.usp_GetCustomerRentalHistory @CustomerID = 1;
PRINT 'Valid customer, no rentals (11)';
EXEC dbo.usp_GetCustomerRentalHistory @CustomerID = 11;
PRINT 'Invalid customer (999)';
EXEC dbo.usp_GetCustomerRentalHistory @CustomerID = 999;
GO

-- Cleanup (commented out) - DESTRUCTIVE
-- DROP PROCEDURE dbo.usp_GetCustomerRentalHistory;
