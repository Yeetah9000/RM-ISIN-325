/*
Routine 01 - Create and populate the database

PURPOSE
  Creates the equipment rental database (Will be refered to as RentalLab), the five related
  tables, a shared charge view, and the initial data

DEPENDENCIES / DATABASE CONTEXT
  None, this is the setup script

DESIGN DECISIONS AND ASSUMPTIONS
-  Each Equipment row is one physical item
-  Rentals holds the dates that are shared by all items on the rental
-  ReturnDate NULL = the rental is still open
- Money is DECIMAL(10,2)
- RentalItems primary key (RentalID, EquipmentID) stops the same item
  from appearing twice on one rental
- CHARGE RULE (used by routines through dbo.vw_RentalItemCharges):
  BillableDays  = DATEDIFF(DAY, StartDate, DueDate), minimum 1
  AgreedCharge  = AgreedDailyRate * BillableDays
  The PLANNED duration is used, not the actual return date. No taxes,
  deposits, discounts or late fees.
- REFERENCE DATE for overdue logic is fixed at 2026-06-30 in every
  routine that needs it (not GETDATE()), so results never change

 RELATIONSHIPS (one-to-many, parent -> child)
  EquipmentCategories 1--* Equipment
  Customers           1--* Rentals
  Rentals             1--* RentalItems
  Equipment           1--* RentalItems
  (Rentals and Equipment are many-to-many, RentalItems is the bridge)

EXPECTED RESULTS
  12 customers, 4 categories, 16 equipment, 20 rentals, 40 rental items
  Two rejected inserts

CLEANUP
  DESTRUCTIVE - The first block drops and recreates RentalLab
  To remove everything: DROP DATABASE RentalLab
*/


USE master;
GO

-- DESTRUCTIVE: drops any existing copy of RentalLab
IF DB_ID(N'RentalLab') IS NOT NULL
BEGIN
    ALTER DATABASE RentalLab SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RentalLab;
END;
GO

CREATE DATABASE RentalLab;
GO
USE RentalLab;
GO

-- Tables 
CREATE TABLE dbo.Customers
(
    CustomerID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customers PRIMARY KEY,
    FirstName     NVARCHAR(50)  NOT NULL,
    LastName      NVARCHAR(50)  NOT NULL,
    City          NVARCHAR(60)  NOT NULL,
    StateProvince NVARCHAR(30)  NOT NULL,
    Country       NVARCHAR(40)  NOT NULL
);

CREATE TABLE dbo.EquipmentCategories
(
    CategoryID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_EquipmentCategories PRIMARY KEY,
    CategoryName NVARCHAR(60) NOT NULL CONSTRAINT UQ_EquipmentCategories_Name UNIQUE
);

CREATE TABLE dbo.Equipment
(
    EquipmentID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment PRIMARY KEY,
    CategoryID    INT            NOT NULL CONSTRAINT FK_Equipment_Category
                                  REFERENCES dbo.EquipmentCategories(CategoryID),
    EquipmentName NVARCHAR(80)   NOT NULL,
    DailyRate     DECIMAL(10,2)  NOT NULL CONSTRAINT CK_Equipment_DailyRate CHECK (DailyRate > 0)
);

CREATE TABLE dbo.Rentals
(
    RentalID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Rentals PRIMARY KEY,
    CustomerID INT  NOT NULL CONSTRAINT FK_Rentals_Customer REFERENCES dbo.Customers(CustomerID),
    StartDate  DATE NOT NULL,
    DueDate    DATE NOT NULL,
    ReturnDate DATE NULL,                       -- NULL = rental still open
    CONSTRAINT CK_Rentals_DueAfterStart    CHECK (DueDate >= StartDate),
    CONSTRAINT CK_Rentals_ReturnAfterStart CHECK (ReturnDate IS NULL OR ReturnDate >= StartDate)
);

CREATE TABLE dbo.RentalItems
(
    RentalID        INT           NOT NULL CONSTRAINT FK_RentalItems_Rental    REFERENCES dbo.Rentals(RentalID),
    EquipmentID     INT           NOT NULL CONSTRAINT FK_RentalItems_Equipment REFERENCES dbo.Equipment(EquipmentID),
    AgreedDailyRate DECIMAL(10,2) NOT NULL CONSTRAINT CK_RentalItems_Rate CHECK (AgreedDailyRate > 0),
    CONSTRAINT PK_RentalItems PRIMARY KEY (RentalID, EquipmentID)
);
GO

-- Shared charge view
CREATE VIEW dbo.vw_RentalItemCharges
AS
SELECT  r.RentalID,
        r.CustomerID,
        ri.EquipmentID,
        r.StartDate,
        r.DueDate,
        r.ReturnDate,
        ri.AgreedDailyRate,
        CASE WHEN DATEDIFF(DAY, r.StartDate, r.DueDate) < 1 THEN 1
             ELSE DATEDIFF(DAY, r.StartDate, r.DueDate) END                    AS BillableDays,
        ri.AgreedDailyRate *
        CASE WHEN DATEDIFF(DAY, r.StartDate, r.DueDate) < 1 THEN 1
             ELSE DATEDIFF(DAY, r.StartDate, r.DueDate) END                    AS AgreedCharge
FROM    dbo.Rentals r, dbo.RentalItems ri
WHERE   r.RentalID = ri.RentalID;
GO

-- Initial data
SET IDENTITY_INSERT dbo.Customers ON;
INSERT dbo.Customers (CustomerID, FirstName, LastName, City, StateProvince, Country) VALUES
 (1,  N'Alice', N'Johnson', N'Grand Rapids', N'MI', N'USA'),
 (2,  N'Brian', N'Smith',   N'Grand Rapids', N'MI', N'USA'),
 (3,  N'Carla', N'Gomez',   N'Detroit',      N'MI', N'USA'),
 (4,  N'David', N'Lee',     N'Detroit',      N'MI', N'USA'),
 (5,  N'Emma',  N'Brown',   N'Chicago',      N'IL', N'USA'),
 (6,  N'Frank', N'Miller',  N'Chicago',      N'IL', N'USA'),
 (7,  N'Grace', N'Wilson',  N'Toledo',       N'OH', N'USA'),
 (8,  N'Henry', N'Davis',   N'Toledo',       N'OH', N'USA'),
 (9,  N'Irene', N'Clark',   N'Lansing',      N'MI', N'USA'),
 (10, N'Jack',  N'Turner',  N'Lansing',      N'MI', N'USA'),
 (11, N'Karen', N'Young',   N'Grand Rapids', N'MI', N'USA'),   -- no rentals
 (12, N'Leo',   N'Walker',  N'Chicago',      N'IL', N'USA');   -- no rentals
SET IDENTITY_INSERT dbo.Customers OFF;

SET IDENTITY_INSERT dbo.EquipmentCategories ON;
INSERT dbo.EquipmentCategories (CategoryID, CategoryName) VALUES
 (1, N'Power Tools'), (2, N'Audio Visual'), (3, N'Lawn and Garden'), (4, N'Party Supplies');
SET IDENTITY_INSERT dbo.EquipmentCategories OFF;

SET IDENTITY_INSERT dbo.Equipment ON;
INSERT dbo.Equipment (EquipmentID, CategoryID, EquipmentName, DailyRate) VALUES
 (1,  1, N'Cordless Drill',           12.00),
 (2,  1, N'Circular Saw',             18.00),
 (3,  1, N'Pressure Washer',          40.00),
 (4,  1, N'Jackhammer',               75.00),   -- never rented
 (5,  2, N'Projector',                35.00),
 (6,  2, N'PA Speaker System',        45.00),
 (7,  2, N'Camera Tripod Kit',        15.00),
 (8,  2, N'Wireless Mic Set',         25.00),
 (9,  3, N'Lawn Mower',               30.00),
 (10, 3, N'Hedge Trimmer',            20.00),
 (11, 3, N'Wood Chipper',             85.00),
 (12, 3, N'Leaf Blower',              14.00),   -- never rented
 (13, 4, N'Folding Tables (Set of 6)',22.00),
 (14, 4, N'Pop-up Tent',              28.00),
 (15, 4, N'Popcorn Machine',          24.00),
 (16, 4, N'Chocolate Fountain',       32.00);   -- never rented
SET IDENTITY_INSERT dbo.Equipment OFF;

-- Reference date for the whole assignment is 2026-06-30
-- Rentals 4, 12, 20 are overdue, 16 and 18 are open but not yet due
SET IDENTITY_INSERT dbo.Rentals ON;
INSERT dbo.Rentals (RentalID, CustomerID, StartDate, DueDate, ReturnDate) VALUES
 (1,  1, '2026-01-05', '2026-01-08', '2026-01-08'),
 (2,  1, '2026-02-10', '2026-02-14', '2026-02-16'),   -- returned late
 (3,  1, '2026-04-01', '2026-04-03', '2026-04-03'),
 (4,  1, '2026-06-10', '2026-06-15', NULL),           -- overdue
 (5,  2, '2026-01-20', '2026-01-25', '2026-01-24'),
 (6,  2, '2026-03-12', '2026-03-15', '2026-03-15'),
 (7,  2, '2026-05-05', '2026-05-07', '2026-05-09'),   -- returned late
 (8,  3, '2026-02-02', '2026-02-05', '2026-02-05'),
 (9,  3, '2026-03-28', '2026-04-02', '2026-04-01'),   -- spans March/April
 (10, 4, '2026-04-15', '2026-04-20', '2026-04-22'),   -- returned late
 (11, 5, '2026-05-20', '2026-05-27', '2026-05-27'),
 (12, 5, '2026-06-01', '2026-06-05', NULL),           -- overdue
 (13, 5, '2026-06-20', '2026-06-24', '2026-06-24'),
 (14, 6, '2026-03-01', '2026-03-04', '2026-03-04'),
 (15, 7, '2026-01-30', '2026-02-03', '2026-02-02'),   -- spans Jan/Feb
 (16, 7, '2026-06-25', '2026-07-05', NULL),           -- open, spans Jun/Jul
 (17, 8, '2026-05-29', '2026-06-02', '2026-06-03'),   -- returned late, spans May/Jun
 (18, 9, '2026-06-28', '2026-07-02', NULL),           -- open
 (19, 10,'2026-04-30', '2026-04-30', '2026-04-30'),   -- same-day: 1 billable day minimum
 (20, 4, '2026-06-15', '2026-06-18', NULL);           -- overdue
SET IDENTITY_INSERT dbo.Rentals OFF;

INSERT dbo.RentalItems (RentalID, EquipmentID, AgreedDailyRate) VALUES
 (1, 1, 12.00), (1, 5, 35.00),
 (2, 9, 30.00), (2,10, 20.00), (2,13, 22.00),
 (3, 2, 18.00),
 (4, 3, 40.00), (4, 6, 45.00),
 (5,14, 28.00), (5,15, 24.00),
 (6, 7, 15.00), (6, 8, 25.00),
 (7,11, 85.00), (7, 9, 28.00),
 (8, 1, 11.00), (8, 2, 18.00),
 (9, 5, 35.00), (9, 6, 45.00), (9,13, 22.00),
 (10,3, 40.00),
 (11,14,28.00), (11,13,22.00), (11,6,45.00),
 (12,9, 30.00), (12,11,85.00),
 (13,15,24.00),
 (14,5, 32.00), (14, 8,25.00),
 (15,10,20.00), (15,14,28.00),
 (16,6, 45.00), (16, 8,25.00), (16,7,15.00),
 (17,2, 18.00), (17, 1,12.00),
 (18,13,22.00), (18,14,28.00),
 (19,7, 15.00),
 (20,3, 40.00), (20, 2,18.00);
GO

-- Demonstrate rejected inserts
PRINT ' Rejected insert 1: due date earlier than start date';
BEGIN TRY
    INSERT dbo.Rentals (CustomerID, StartDate, DueDate) VALUES (1, '2026-07-10', '2026-07-01');
END TRY
BEGIN CATCH
    PRINT 'REJECTED (expected): ' + ERROR_MESSAGE();
END CATCH;


PRINT ' Rejected insert 2: same item twice on one rental';
BEGIN TRY
    INSERT dbo.RentalItems (RentalID, EquipmentID, AgreedDailyRate) VALUES (1, 1, 12.00);
END TRY
BEGIN CATCH
    PRINT 'REJECTED (expected): ' + ERROR_MESSAGE();
END CATCH;


-- Verification: row counts
SELECT 'Customers' AS TableName, COUNT(*) AS Rows FROM dbo.Customers
UNION ALL SELECT 'EquipmentCategories', COUNT(*) FROM dbo.EquipmentCategories
UNION ALL SELECT 'Equipment',           COUNT(*) FROM dbo.Equipment
UNION ALL SELECT 'Rentals',             COUNT(*) FROM dbo.Rentals
UNION ALL SELECT 'RentalItems',         COUNT(*) FROM dbo.RentalItems;
-- Expected: 12, 4, 16, 20, 40

-- Cleanup (commented out on purpose)
-- DESTRUCTIVE
-- USE master; ALTER DATABASE RentalLab SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE RentalLab;
