/*
Routine 17 - Implement restricted database access
PURPOSE      : Create a reporting view, a user and a role that can read the view but cannot modify the underlying tables.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql. Needs sysadmin.
ASSUMPTIONS  : The user is created WITHOUT LOGIN so EXECUTE AS USER works without a password. SELECT is granted only on the view.
EXPECTED     : The view query returns rows. The UPDATE fails with error 229 (permission denied) and customer 1 stays in Grand Rapids.
CLEANUP      : Drop the user, role and view (commented at the end). Run the cleanup before re-running this script.
*/
USE RentalLab;
GO

-- Reporting view
CREATE OR ALTER VIEW dbo.vw_CustomerRentalReport
AS
SELECT  c.CustomerID, c.FirstName + N' ' + c.LastName AS CustomerName, c.City,
        x.RentalID, x.StartDate, x.DueDate, x.ReturnDate,
        e.EquipmentName, x.BillableDays, x.AgreedCharge
FROM    dbo.Customers c, dbo.vw_RentalItemCharges x, dbo.Equipment e
WHERE   c.CustomerID = x.CustomerID AND x.EquipmentID = e.EquipmentID;
GO

-- User, role and permissions
CREATE USER ReportReaderUser WITHOUT LOGIN;
CREATE ROLE rpt_ReportViewer;
GRANT SELECT ON dbo.vw_CustomerRentalReport TO rpt_ReportViewer;
ALTER ROLE rpt_ReportViewer ADD MEMBER ReportReaderUser;
GO

-- Run as the restricted user
EXECUTE AS USER = N'ReportReaderUser';
SELECT USER_NAME() AS RunningAs;

-- Allowed: read the view
SELECT TOP (5) CustomerName, RentalID, EquipmentName, AgreedCharge
FROM   dbo.vw_CustomerRentalReport
ORDER BY RentalID;

-- Denied: modify an underlying table
BEGIN TRY
    UPDATE dbo.Customers SET City = N'Changed' WHERE CustomerID = 1;
END TRY
BEGIN CATCH
    PRINT 'DENIED (expected) error ' + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;
REVERT;
GO

-- Confirm the data did not change
SELECT CustomerID, City FROM dbo.Customers WHERE CustomerID = 1;
GO

/* Cleanup (commented out) - DESTRUCTIVE
DROP USER ReportReaderUser;
DROP ROLE rpt_ReportViewer;
DROP VIEW dbo.vw_CustomerRentalReport;
*/
