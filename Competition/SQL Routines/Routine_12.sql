/*
Routine 12 - Terminate a lab connection
PURPOSE      : Open a second connection, find its session ID, and kill it from the first connection.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql. Needs two query windows: Connection A (this window) and Connection B (the lab connection).
ASSUMPTIONS  : Only connection B is killed, the script refuses to kill its own session. When a session is killed, SQL Server rolls back its open (uncommitted) transaction.
EXPECTED     : Connection B's session is listed before the kill and gone after. The demo table has 1 uncommitted row before and 0 rows after.
CLEANUP      : DROP TABLE dbo.LabKillDemo (commented at the end).
*/
USE RentalLab;
GO

-- Step 1 (Connection A): demo table
IF OBJECT_ID(N'dbo.LabKillDemo') IS NULL
    CREATE TABLE dbo.LabKillDemo (Id INT IDENTITY PRIMARY KEY, Note NVARCHAR(100) NOT NULL);
GO

/* Step 2 (Connection B): open a NEW query window, run this, and leave it open
USE RentalLab;
SELECT @@SPID AS MySessionID;
BEGIN TRANSACTION;
INSERT dbo.LabKillDemo (Note) VALUES (N'uncommitted row from connection B');
*/

-- Step 3 (Connection A): sessions before the kill
SELECT session_id, login_name, DB_NAME(database_id) AS DatabaseContext, login_time
FROM   sys.dm_exec_sessions
WHERE  is_user_process = 1;

SELECT COUNT(*) AS RowsBeforeKill FROM dbo.LabKillDemo WITH (NOLOCK);
GO

-- Step 4 (Connection A): kill connection B only. Type its session ID below
DECLARE @TargetSpid INT = 0; -- Replace "0" with session ID
DECLARE @sql NVARCHAR(20) = N'KILL ' + CAST(@TargetSpid AS NVARCHAR(10));

IF @TargetSpid IN (0, @@SPID)
    PRINT 'Set @TargetSpid to the session ID of connection B. Nothing was killed.'
ELSE
    EXEC (@sql);
GO

-- Step 5 (Connection A): evidence
SELECT session_id, login_name FROM sys.dm_exec_sessions WHERE is_user_process = 1;
SELECT COUNT(*) AS RowsAfterKill FROM dbo.LabKillDemo;
GO

-- Cleanup (commented out) - DESTRUCTIVE
-- DROP TABLE dbo.LabKillDemo;
