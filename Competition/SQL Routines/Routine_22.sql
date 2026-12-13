/*
Routine 22 - Demonstrate transaction handling
PURPOSE      : dbo.usp_CreateRental inserts a rental and two rental items as one all-or-nothing transaction, using TRY...CATCH, ROLLBACK and THROW.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : The procedure copies the current daily rate of each equipment item. The deliberate failure passes the same item twice: the rental row is inserted first, then the second item breaks the (RentalID, EquipmentID) primary key, so the rollback is what removes the rental row.
EXPECTED     : Success: customer 12 gets a new rental with items 7 and 15 (rentals +1, items +2). Failure: error 2627 is caught, counts do not change, and there is no rental for customer 12 starting 2026-06-30.
CLEANUP      : Delete the demo rental (commented at the end).
*/
USE RentalLab;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateRental
    @CustomerID   INT,
    @StartDate    DATE,
    @DueDate      DATE,
    @EquipmentID1 INT,
    @EquipmentID2 INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT dbo.Rentals (CustomerID, StartDate, DueDate) VALUES (@CustomerID, @StartDate, @DueDate);
        DECLARE @RentalID INT = SCOPE_IDENTITY();

        INSERT dbo.RentalItems (RentalID, EquipmentID, AgreedDailyRate)
        SELECT @RentalID, EquipmentID, DailyRate FROM dbo.Equipment WHERE EquipmentID = @EquipmentID1;

        INSERT dbo.RentalItems (RentalID, EquipmentID, AgreedDailyRate)
        SELECT @RentalID, EquipmentID, DailyRate FROM dbo.Equipment WHERE EquipmentID = @EquipmentID2;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Counts before
SELECT (SELECT COUNT(*) FROM dbo.Rentals) AS RentalsBefore, (SELECT COUNT(*) FROM dbo.RentalItems) AS ItemsBefore;
GO

-- Test 1: success
EXEC dbo.usp_CreateRental @CustomerID = 12, @StartDate = '2026-06-29', @DueDate = '2026-07-02',
                          @EquipmentID1 = 7, @EquipmentID2 = 15;

SELECT r.RentalID, r.CustomerID, r.StartDate, ri.EquipmentID, ri.AgreedDailyRate
FROM   dbo.Rentals r, dbo.RentalItems ri
WHERE  r.RentalID = ri.RentalID AND r.CustomerID = 12 AND r.StartDate = '2026-06-29';
GO

-- Test 2: deliberate failure (same item twice)
BEGIN TRY
    EXEC dbo.usp_CreateRental @CustomerID = 12, @StartDate = '2026-06-30', @DueDate = '2026-07-03',
                              @EquipmentID1 = 7, @EquipmentID2 = 7;
END TRY
BEGIN CATCH
    PRINT 'Caught (expected) error ' + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;
GO

-- Verification
SELECT (SELECT COUNT(*) FROM dbo.Rentals) AS RentalsAfter,
       (SELECT COUNT(*) FROM dbo.RentalItems) AS ItemsAfter;

SELECT COUNT(*) AS PartialRentals
FROM   dbo.Rentals WHERE CustomerID = 12 AND StartDate = '2026-06-30';
GO

/* Cleanup of the demo rental (commented out) - DESTRUCTIVE
DELETE ri FROM dbo.RentalItems ri, dbo.Rentals r WHERE ri.RentalID = r.RentalID AND r.CustomerID = 12 AND r.StartDate = '2026-06-29';
DELETE FROM dbo.Rentals WHERE CustomerID = 12 AND StartDate = '2026-06-29';
*/
