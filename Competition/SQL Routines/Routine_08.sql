/*
Routine 08 - Update current rental rates
PURPOSE      : Raise current daily rates for the Power Tools category by 8% and prove historical RentalItems rates are unchanged.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql. Run ONCE: each run raises the rates another 8%.
ASSUMPTIONS  : Rates rounded to 2 decimals. EXCEPT comparing RentalItems before and after must return zero rows.
EXPECTED     : Before/after: Cordless Drill 12.00->12.96, Circular Saw 18.00->19.44, Pressure Washer 40.00->43.20, Jackhammer 75.00->81.00. RentalItems comparison returns 0 rows.
CLEANUP      : To restore: UPDATE Equipment rates back to 12.00, 18.00, 40.00, 75.00 (commented block at the end).
*/
USE RentalLab;
GO

DECLARE @CategoryName NVARCHAR(60) = N'Power Tools';

-- Snapshots BEFORE the change
SELECT e.EquipmentID, e.EquipmentName, e.DailyRate
INTO   #EquipBefore
FROM   dbo.Equipment e, dbo.EquipmentCategories ec
WHERE  e.CategoryID = ec.CategoryID AND ec.CategoryName = @CategoryName;

SELECT RentalID, EquipmentID, AgreedDailyRate INTO #RentalItemsBefore FROM dbo.RentalItems;

PRINT 'Affected equipment BEFORE';
SELECT * FROM #EquipBefore ORDER BY EquipmentID;

-- DATA CHANGE: +8% on current rates
UPDATE dbo.Equipment
SET    DailyRate = ROUND(DailyRate * 1.08, 2)
WHERE  CategoryID = (SELECT CategoryID FROM dbo.EquipmentCategories WHERE CategoryName = @CategoryName);

PRINT 'Affected equipment AFTER';
SELECT  b.EquipmentID, b.EquipmentName, b.DailyRate AS OldRate, e.DailyRate AS NewRate
FROM    #EquipBefore b, dbo.Equipment e
WHERE   b.EquipmentID = e.EquipmentID
ORDER BY b.EquipmentID;

PRINT 'Historical rates: rows that differ from the snapshot (expect none)';
SELECT RentalID, EquipmentID, AgreedDailyRate FROM dbo.RentalItems
EXCEPT
SELECT RentalID, EquipmentID, AgreedDailyRate FROM #RentalItemsBefore;

PRINT 'Example: Pressure Washer agreed rate (40.00) vs current rate (43.20)';
SELECT  ri.RentalID, ri.AgreedDailyRate, e.DailyRate AS CurrentRate
FROM    dbo.RentalItems ri, dbo.Equipment e
WHERE   ri.EquipmentID = e.EquipmentID AND e.EquipmentName = N'Pressure Washer'
ORDER BY ri.RentalID;

DROP TABLE #EquipBefore, #RentalItemsBefore;
GO

/* Restore original rates (commented out) - DESTRUCTIVE
UPDATE dbo.Equipment SET DailyRate = CASE EquipmentName
    WHEN N'Cordless Drill' THEN 12.00 WHEN N'Circular Saw' THEN 18.00
    WHEN N'Pressure Washer' THEN 40.00 WHEN N'Jackhammer' THEN 75.00 END
WHERE EquipmentName IN (N'Cordless Drill', N'Circular Saw', N'Pressure Washer', N'Jackhammer');
*/
