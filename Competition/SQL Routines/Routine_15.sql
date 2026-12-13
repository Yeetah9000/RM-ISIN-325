/*
Routine 15 - Back up the database
PURPOSE      : Create a full backup of RentalLab with T-SQL and show it completed.
DATABASE     : RentalLab (run from master)
DEPENDENCIES : Routine_01.sql. Needs sysadmin.
ASSUMPTIONS  : This SQL Server runs on Linux, so the backup is written on the server, not on the Windows computer running the GUI. Backup location is "/var/opt/mssql/backup/RentalLab_Full.bak". On Linux the SQL Server service account is the mssql user, and it needs write permission on /var/opt/mssql/backup/.
EXPECTED     : Message 'BACKUP DATABASE successfully processed', one backup history row for RentalLab, and RESTORE VERIFYONLY reports the backup is valid.
CLEANUP      : WITH INIT overwrites a file of the same name. Delete the .bak file on the server when finished.
*/
USE master;
GO

-- Server operating system (confirms Linux)
SELECT host_platform, host_distribution FROM sys.dm_os_host_info;

-- DESTRUCTIVE to an existing file of the same name (INIT)
BACKUP DATABASE RentalLab
TO DISK = N'/var/opt/mssql/backup/RentalLab_Full.bak'
WITH INIT, CHECKSUM, STATS = 25;

-- Evidence: backup history
SELECT TOP (1) database_name, backup_start_date, backup_finish_date
FROM   msdb.dbo.backupset
WHERE  database_name = N'RentalLab'
ORDER BY backup_finish_date DESC;

-- Evidence: the file is valid
RESTORE VERIFYONLY FROM DISK = N'/var/opt/mssql/backup/RentalLab_Full.bak';
GO
