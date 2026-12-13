/*
Routine 07 - Insert a category, equipment, and rental
PURPOSE      : Add the Outdoor Recreation category, two equipment items, and one rental containing both for an existing customer, then report it.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Customer 6 (Frank Miller) rents both items 2026-06-26 to 2026-07-03, still open and not yet due at the reference date. Agreed rates are copied from the current Equipment rates. New rental should receive RentalID 21.
EXPECTED     : Joined report with 2 rows: Two-Person Kayak 38.00 and 4-Person Camping Tent 26.00, 7 billable days, charges 266.00 and 182.00.
CLEANUP      : To undo: delete the new RentalItems/Rentals rows, then the two Equipment rows, then the category (see commented block at the end).
*/
USE RentalLab;
GO

BEGIN TRANSACTION;

-- 1) Category
IF NOT EXISTS (SELECT 1 FROM dbo.EquipmentCategories WHERE CategoryName = N'Outdoor Recreation')
    INSERT dbo.EquipmentCategories (CategoryName) VALUES (N'Outdoor Recreation');

-- 2) Two equipment items in that category
DECLARE @CatID INT = (SELECT CategoryID FROM dbo.EquipmentCategories WHERE CategoryName = N'Outdoor Recreation');

IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentName = N'Two-Person Kayak')
    INSERT dbo.Equipment (CategoryID, EquipmentName, DailyRate) VALUES (@CatID, N'Two-Person Kayak', 38.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentName = N'4-Person Camping Tent')
    INSERT dbo.Equipment (CategoryID, EquipmentName, DailyRate) VALUES (@CatID, N'4-Person Camping Tent', 26.00);

-- 3) Rental header for existing customer 6 and its two items
IF NOT EXISTS (SELECT 1 FROM dbo.Rentals WHERE CustomerID = 6 AND StartDate = '2026-06-26')
BEGIN
    INSERT dbo.Rentals (CustomerID, StartDate, DueDate, ReturnDate)
    VALUES (6, '2026-06-26', '2026-07-03', NULL);

    DECLARE @NewRentalID INT = SCOPE_IDENTITY();

    INSERT dbo.RentalItems (RentalID, EquipmentID, AgreedDailyRate)
    SELECT  @NewRentalID, e.EquipmentID, e.DailyRate
    FROM    dbo.Equipment e
    WHERE   e.CategoryID = @CatID;
END;

COMMIT TRANSACTION;
GO

-- Joined report showing the new rental
SELECT  r.RentalID,
        c.FirstName + N' ' + c.LastName AS CustomerName,
        ec.CategoryName,
        e.EquipmentName,
        ri.AgreedDailyRate,
        r.StartDate, r.DueDate, r.ReturnDate
FROM    dbo.Rentals r, dbo.Customers c, dbo.RentalItems ri, dbo.Equipment e, dbo.EquipmentCategories ec
WHERE   r.CustomerID   = c.CustomerID
  AND   r.RentalID     = ri.RentalID
  AND   ri.EquipmentID = e.EquipmentID
  AND   e.CategoryID   = ec.CategoryID
  AND   ec.CategoryName = N'Outdoor Recreation'
ORDER BY e.EquipmentName;
GO

/* Undo (commented out) - DESTRUCTIVE 
DELETE ri FROM dbo.RentalItems ri, dbo.Equipment e WHERE ri.EquipmentID = e.EquipmentID AND e.CategoryID = (SELECT CategoryID FROM dbo.EquipmentCategories WHERE CategoryName = N'Outdoor Recreation');
DELETE FROM dbo.Rentals WHERE CustomerID = 6 AND StartDate = '2026-06-26';
DELETE FROM dbo.Equipment WHERE CategoryID = (SELECT CategoryID FROM dbo.EquipmentCategories WHERE CategoryName = N'Outdoor Recreation');
DELETE FROM dbo.EquipmentCategories WHERE CategoryName = N'Outdoor Recreation';
*/
