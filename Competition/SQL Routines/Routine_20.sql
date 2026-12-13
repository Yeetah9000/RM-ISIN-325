/*
Routine 20 - Use a temporary table
PURPOSE      : Store every customer's total agreed charges in a local temporary table, then find customers above the average of those totals.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : #CustomerTotals is a local temp table (visible only to this session). The average includes customers with a zero total, so it is lower than the average of customers who rented.
EXPECTED     : Average of the 12 totals = 436.33. Above average: Johnson 890.00, Smith 606.00, Gomez 597.00, Brown 1221.00, Wilson 1042.00.
CLEANUP      : The temp table is dropped at the end of the script.
*/
USE RentalLab;
GO

IF OBJECT_ID(N'tempdb..#CustomerTotals') IS NOT NULL DROP TABLE #CustomerTotals;

CREATE TABLE #CustomerTotals
(
    CustomerID   INT           NOT NULL PRIMARY KEY,
    CustomerName NVARCHAR(101) NOT NULL,
    TotalCharges DECIMAL(12,2) NOT NULL
);

INSERT #CustomerTotals (CustomerID, CustomerName, TotalCharges)
SELECT  c.CustomerID,
        c.FirstName + N' ' + c.LastName,
        (SELECT ISNULL(SUM(x.AgreedCharge), 0) FROM dbo.vw_RentalItemCharges x WHERE x.CustomerID = c.CustomerID)
FROM    dbo.Customers c;

PRINT 'Temporary table contents';
SELECT CustomerID, CustomerName, TotalCharges FROM #CustomerTotals ORDER BY CustomerID;

PRINT 'Average of the customer totals';
SELECT CAST(AVG(TotalCharges) AS DECIMAL(12,2)) AS AverageCustomerTotal FROM #CustomerTotals;

PRINT 'Customers above the average';
SELECT  CustomerID, CustomerName, TotalCharges
FROM    #CustomerTotals
WHERE   TotalCharges > (SELECT AVG(TotalCharges) FROM #CustomerTotals)
ORDER BY TotalCharges DESC;

DROP TABLE #CustomerTotals;
GO
