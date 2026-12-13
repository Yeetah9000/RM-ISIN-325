/*
Routine 19 - Demonstrate conditional branching
PURPOSE      : dbo.usp_CustomerRentalStatus uses IF / ELSE IF / ELSE to tell apart a nonexistent customer, a customer with no rentals, and a customer with rental history.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Each outcome returns one row with an OutcomeCode and a Message. The history outcome also shows the rental count and total agreed charges.
EXPECTED     : Customer 999 = NOT FOUND. Customer 11 = NO RENTALS. Customer 1 = HAS HISTORY, 4 rentals, 890.00.
CLEANUP      : DROP PROCEDURE dbo.usp_CustomerRentalStatus (commented at the end).
*/
USE RentalLab;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CustomerRentalStatus
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerID = @CustomerID)
    BEGIN
        SELECT N'NOT FOUND' AS OutcomeCode,
               CONCAT(N'Customer ', @CustomerID, N' does not exist.') AS Message,
               CAST(NULL AS INT) AS RentalCount, CAST(NULL AS DECIMAL(12,2)) AS TotalAgreedCharges;
    END
    ELSE IF NOT EXISTS (SELECT 1 FROM dbo.Rentals WHERE CustomerID = @CustomerID)
    BEGIN
        SELECT N'NO RENTALS' AS OutcomeCode,
               CONCAT(N'Customer ', @CustomerID, N' exists but has no rentals.') AS Message,
               0 AS RentalCount, CAST(0 AS DECIMAL(12,2)) AS TotalAgreedCharges;
    END
    ELSE
    BEGIN
        SELECT N'HAS HISTORY' AS OutcomeCode,
               CONCAT(N'Customer ', @CustomerID, N' has rental history.') AS Message,
               (SELECT COUNT(*) FROM dbo.Rentals r WHERE r.CustomerID = @CustomerID) AS RentalCount,
               (SELECT SUM(x.AgreedCharge) FROM dbo.vw_RentalItemCharges x
                 WHERE x.CustomerID = @CustomerID) AS TotalAgreedCharges;
    END;
END;
GO

EXEC dbo.usp_CustomerRentalStatus @CustomerID = 999;
EXEC dbo.usp_CustomerRentalStatus @CustomerID = 11;
EXEC dbo.usp_CustomerRentalStatus @CustomerID = 1;
GO

-- Cleanup (commented out) - DESTRUCTIVE
-- DROP PROCEDURE dbo.usp_CustomerRentalStatus;
