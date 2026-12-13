/*
Routine 16 - Restore the database under a different name
PURPOSE      : Restore the Routine 15 backup as RentalLab_Restored and verify it.
DATABASE     : RentalLab_Restored
DEPENDENCIES : Routine_15.sql (the .bak file must exist on the server). Needs sysadmin.
ASSUMPTIONS  : SQL Server runs on Linux, so all paths are on the server. WITH MOVE puts the data and log in new files in /var/opt/mssql/data/ so they do not clash with the original's files.
EXPECTED     : Message 'RESTORE DATABASE successfully processed', row counts match the original in every table, and the sample query returns data.
CLEANUP      : DROP DATABASE RentalLab_Restored (commented at the end). If it already exists, drop it before re-running.
*/
USE master;
GO

-- Logical file names stored in the backup
RESTORE FILELISTONLY FROM DISK = N'/var/opt/mssql/backup/RentalLab_Full.bak';

RESTORE DATABASE RentalLab_Restored
FROM DISK = N'/var/opt/mssql/backup/RentalLab_Full.bak'
WITH MOVE N'RentalLab'     TO N'/var/opt/mssql/data/RentalLab_Restored.mdf',
     MOVE N'RentalLab_log' TO N'/var/opt/mssql/data/RentalLab_Restored_log.ldf',
     STATS = 25;
GO

-- Verification: record counts, original vs restored
SELECT N'Customers' AS TableName,
       (SELECT COUNT(*) FROM RentalLab.dbo.Customers)          AS Original,
       (SELECT COUNT(*) FROM RentalLab_Restored.dbo.Customers) AS Restored
UNION ALL SELECT N'Equipment',   (SELECT COUNT(*) FROM RentalLab.dbo.Equipment),   (SELECT COUNT(*) FROM RentalLab_Restored.dbo.Equipment)
UNION ALL SELECT N'Rentals',     (SELECT COUNT(*) FROM RentalLab.dbo.Rentals),     (SELECT COUNT(*) FROM RentalLab_Restored.dbo.Rentals)
UNION ALL SELECT N'RentalItems', (SELECT COUNT(*) FROM RentalLab.dbo.RentalItems), (SELECT COUNT(*) FROM RentalLab_Restored.dbo.RentalItems);

-- Verification: sample query on the restored copy
SELECT TOP (5) c.FirstName + N' ' + c.LastName AS CustomerName, SUM(x.AgreedCharge) AS TotalAgreedCharges
FROM   RentalLab_Restored.dbo.Customers c, RentalLab_Restored.dbo.vw_RentalItemCharges x
WHERE  c.CustomerID = x.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName
ORDER BY TotalAgreedCharges DESC;
GO

-- Cleanup (commented out) - DESTRUCTIVE
-- DROP DATABASE RentalLab_Restored;
