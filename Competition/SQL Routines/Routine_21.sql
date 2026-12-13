/*
Routine 21 - Join tables across databases
PURPOSE      : Create a second database of equipment maintenance records and use three-part names to report equipment with both rental and maintenance history.
DATABASE     : RentalMaintenance and RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : EquipmentID in MaintenanceRecords has no foreign key because a foreign key cannot cross databases. Rentals and maintenance are each totaled per equipment item BEFORE joining, so an item with several records in both sources does not multiply the totals.
EXPECTED     : 5 rows: Cordless Drill (3 rentals / 117.00, 2 maintenance / 85.00), Circular Saw (4 / 216.00, 1 / 40.00), Pressure Washer (3 / 520.00, 2 / 310.00), Projector (3 / 376.00, 1 / 60.00), Lawn Mower (3 / 296.00, 3 / 145.00).
CLEANUP      : DESTRUCTIVE - the first block drops and recreates RentalMaintenance. To remove it: DROP DATABASE RentalMaintenance (commented at the end).
*/
USE master;
GO

-- DESTRUCTIVE: drops any existing copy of RentalMaintenance
IF DB_ID(N'RentalMaintenance') IS NOT NULL
BEGIN
    ALTER DATABASE RentalMaintenance SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RentalMaintenance;
END;
GO

CREATE DATABASE RentalMaintenance;
GO
USE RentalMaintenance;
GO

CREATE TABLE dbo.MaintenanceRecords
(
    MaintenanceID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    EquipmentID     INT           NOT NULL,
    MaintenanceDate DATE          NOT NULL,
    Description     NVARCHAR(200) NOT NULL,
    Cost            DECIMAL(10,2) NOT NULL CHECK (Cost >= 0)
);

INSERT dbo.MaintenanceRecords (EquipmentID, MaintenanceDate, Description, Cost) VALUES
 (1, '2026-01-02', N'Battery replacement',   45.00),
 (1, '2026-05-15', N'Chuck inspection',      40.00),
 (2, '2026-03-10', N'Blade replacement',     40.00),
 (3, '2026-02-20', N'Pump service',         150.00),
 (3, '2026-06-01', N'Hose and nozzle kit',  160.00),
 (5, '2026-04-05', N'Lamp replacement',      60.00),
 (9, '2026-02-01', N'Blade sharpening',      35.00),
 (9, '2026-04-10', N'Oil change',            30.00),
 (9, '2026-06-05', N'Spark plug and filter', 80.00),
 (4, '2026-03-03', N'Chisel replacement',   120.00),   -- never rented
 (12,'2026-05-20', N'Fuel line repair',      25.00);   -- never rented
GO

-- Three-part names: database.schema.object
SELECT  e.EquipmentID, e.EquipmentName,
        r.RentalAppearances, r.TotalAgreedCharges,
        m.MaintenanceCount,  m.TotalMaintenanceCost
FROM    RentalLab.dbo.Equipment e,
        (SELECT EquipmentID, COUNT(*) AS RentalAppearances, SUM(AgreedCharge) AS TotalAgreedCharges
           FROM RentalLab.dbo.vw_RentalItemCharges
          GROUP BY EquipmentID) r,
        (SELECT EquipmentID, COUNT(*) AS MaintenanceCount, SUM(Cost) AS TotalMaintenanceCost
           FROM RentalMaintenance.dbo.MaintenanceRecords
          GROUP BY EquipmentID) m
WHERE   e.EquipmentID = r.EquipmentID
  AND   e.EquipmentID = m.EquipmentID
ORDER BY e.EquipmentID;
GO

-- Cleanup (commented out) - DESTRUCTIVE
-- USE master; ALTER DATABASE RentalMaintenance SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE RentalMaintenance;
