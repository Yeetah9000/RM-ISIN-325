/*
Routine 13 - Create an audit trigger
PURPOSE      : Record inserts, updates and deletes on dbo.Equipment in an audit table.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : One AFTER trigger handles all three operations and writes one audit row per affected row. Operation is found from inserted/deleted: only inserted = INSERT, only deleted = DELETE, both = UPDATE. Login is ORIGINAL_LOGIN(). The demo rows are removed at the end of the demo.
EXPECTED     : EquipmentAudit shows 9 rows: 3 INSERT, 3 UPDATE (old and new values), 3 DELETE, each from one statement that affected 3 rows.
CLEANUP      : Drop the trigger and audit table (commented at the end).
*/
USE RentalLab;
GO

IF OBJECT_ID(N'dbo.EquipmentAudit') IS NULL
CREATE TABLE dbo.EquipmentAudit
(
    AuditID          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_EquipmentAudit PRIMARY KEY,
    Operation        VARCHAR(6)    NOT NULL,
    EquipmentID      INT           NOT NULL,
    OldEquipmentName NVARCHAR(80)  NULL,
    NewEquipmentName NVARCHAR(80)  NULL,
    OldDailyRate     DECIMAL(10,2) NULL,
    NewDailyRate     DECIMAL(10,2) NULL,
    OldCategoryID    INT           NULL,
    NewCategoryID    INT           NULL,
    ChangedAt        DATETIME2(3)  NOT NULL CONSTRAINT DF_EquipmentAudit_ChangedAt DEFAULT (SYSDATETIME()),
    LoginName        SYSNAME       NOT NULL CONSTRAINT DF_EquipmentAudit_Login DEFAULT (ORIGINAL_LOGIN())
);
GO

CREATE OR ALTER TRIGGER dbo.trg_Equipment_Audit
ON dbo.Equipment
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT: in inserted, not in deleted
    INSERT dbo.EquipmentAudit (Operation, EquipmentID, NewEquipmentName, NewDailyRate, NewCategoryID)
    SELECT 'INSERT', i.EquipmentID, i.EquipmentName, i.DailyRate, i.CategoryID
    FROM   inserted i
    WHERE  NOT EXISTS (SELECT 1 FROM deleted d WHERE d.EquipmentID = i.EquipmentID);

    -- DELETE: in deleted, not in inserted
    INSERT dbo.EquipmentAudit (Operation, EquipmentID, OldEquipmentName, OldDailyRate, OldCategoryID)
    SELECT 'DELETE', d.EquipmentID, d.EquipmentName, d.DailyRate, d.CategoryID
    FROM   deleted d
    WHERE  NOT EXISTS (SELECT 1 FROM inserted i WHERE i.EquipmentID = d.EquipmentID);

    -- UPDATE: in both
    INSERT dbo.EquipmentAudit (Operation, EquipmentID, OldEquipmentName, NewEquipmentName,
                               OldDailyRate, NewDailyRate, OldCategoryID, NewCategoryID)
    SELECT 'UPDATE', i.EquipmentID, d.EquipmentName, i.EquipmentName,
           d.DailyRate, i.DailyRate, d.CategoryID, i.CategoryID
    FROM   inserted i, deleted d
    WHERE  i.EquipmentID = d.EquipmentID;
END;
GO

-- Demo: each statement affects three rows
INSERT dbo.Equipment (CategoryID, EquipmentName, DailyRate) VALUES
 (1, N'Audit Test A', 10.00), (1, N'Audit Test B', 11.00), (1, N'Audit Test C', 12.00);

UPDATE dbo.Equipment
SET    DailyRate = DailyRate + 1.00, EquipmentName = REPLACE(EquipmentName, N'Audit Test', N'Audit Updated')
WHERE  EquipmentName LIKE N'Audit Test %';

DELETE FROM dbo.Equipment WHERE EquipmentName LIKE N'Audit Updated %';
GO

-- Audit results
SELECT AuditID, Operation, EquipmentID, OldEquipmentName, NewEquipmentName,
       OldDailyRate, NewDailyRate, ChangedAt, LoginName
FROM   dbo.EquipmentAudit
ORDER BY AuditID;

SELECT Operation, COUNT(*) AS AuditRows FROM dbo.EquipmentAudit GROUP BY Operation;
GO

/* Cleanup (commented out) - DESTRUCTIVE
DROP TRIGGER dbo.trg_Equipment_Audit;
DROP TABLE dbo.EquipmentAudit;
*/
