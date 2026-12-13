/*
Routine 24 - Create related phone records
PURPOSE      : Create dbo.SyntheticCustomerPhones and load it for at least 90% of the Routine 23 customers.
DATABASE     : RentalLab
DEPENDENCIES : Routine_23.sql
ASSUMPTIONS  : All numbers are fake, formatted (AAA) 555-01XX, the range reserved for fictional use. Customers whose ID is divisible by 12 get no phone. Customers whose ID is divisible by 5 also get a second Mobile number. UNIQUE(PhoneNumber) stops a number being used twice and the foreign key stops phones without a customer.
EXPECTED     : 9167 of 10000 customers have a phone (91.67%), 0 phones without a customer, 0 duplicate numbers, 1834 customers have two numbers and 7333 have one.
CLEANUP      : DESTRUCTIVE - the script drops dbo.SyntheticCustomerPhones if it exists. The drop command is commented at the end.
*/
USE RentalLab;
GO
-- DESTRUCTIVE: drops an existing phone table
IF OBJECT_ID(N'dbo.SyntheticCustomerPhones') IS NOT NULL DROP TABLE dbo.SyntheticCustomerPhones;
GO
CREATE TABLE dbo.SyntheticCustomerPhones
(
    PhoneID             INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_SyntheticCustomerPhones PRIMARY KEY,
    SyntheticCustomerID INT         NOT NULL
        CONSTRAINT FK_SynPhones_Customer REFERENCES dbo.SyntheticCustomers(SyntheticCustomerID),
    PhoneNumber         VARCHAR(20) NOT NULL
        CONSTRAINT UQ_SynPhones_Number UNIQUE,
    PhoneType           VARCHAR(10) NOT NULL
        CONSTRAINT CK_SynPhones_Type CHECK (PhoneType IN ('Primary', 'Mobile'))
);
GO

-- Primary numbers (customers whose ID is divisible by 12 are skipped on purpose)
INSERT dbo.SyntheticCustomerPhones (SyntheticCustomerID, PhoneNumber, PhoneType)
SELECT  c.SyntheticCustomerID,
        '(' + CAST(200 + c.SyntheticCustomerID / 100 AS VARCHAR(3)) + ') 555-01'
            + RIGHT('0' + CAST(c.SyntheticCustomerID % 100 AS VARCHAR(2)), 2),
        'Primary'
FROM    dbo.SyntheticCustomers c
WHERE   c.SyntheticCustomerID % 12 <> 0;

-- Second (Mobile) numbers for customers whose ID is divisible by 5
INSERT dbo.SyntheticCustomerPhones (SyntheticCustomerID, PhoneNumber, PhoneType)
SELECT  c.SyntheticCustomerID,
        '(' + CAST(200 + (10000 + c.SyntheticCustomerID) / 100 AS VARCHAR(3)) + ') 555-01'
            + RIGHT('0' + CAST((10000 + c.SyntheticCustomerID) % 100 AS VARCHAR(2)), 2),
        'Mobile'
FROM    dbo.SyntheticCustomers c
WHERE   c.SyntheticCustomerID % 12 <> 0
  AND   c.SyntheticCustomerID % 5  = 0;
GO

-- Verification queries
-- Customer coverage
SELECT (SELECT COUNT(*) FROM dbo.SyntheticCustomers) AS TotalCustomers,
       (SELECT COUNT(DISTINCT SyntheticCustomerID) FROM dbo.SyntheticCustomerPhones) AS CustomersWithPhone,
       CAST(100.0 * (SELECT COUNT(DISTINCT SyntheticCustomerID) FROM dbo.SyntheticCustomerPhones)
                  / (SELECT COUNT(*) FROM dbo.SyntheticCustomers) AS DECIMAL(5,2)) AS CoveragePercent;

-- Phones with no matching customer
SELECT COUNT(*) AS OrphanPhones
FROM   dbo.SyntheticCustomerPhones p
WHERE  NOT EXISTS (SELECT 1 FROM dbo.SyntheticCustomers c WHERE c.SyntheticCustomerID = p.SyntheticCustomerID);

-- Phone numbers used more than once
SELECT PhoneNumber, COUNT(*) AS TimesUsed
FROM   dbo.SyntheticCustomerPhones
GROUP BY PhoneNumber
HAVING COUNT(*) > 1;

-- Phones per customer
SELECT PhonesPerCustomer, COUNT(*) AS Customers
FROM  (SELECT SyntheticCustomerID, COUNT(*) AS PhonesPerCustomer
       FROM dbo.SyntheticCustomerPhones GROUP BY SyntheticCustomerID) q
GROUP BY PhonesPerCustomer
ORDER BY PhonesPerCustomer;

GO

-- Cleanup (commented out) - DESTRUCTIVE
-- DROP TABLE dbo.SyntheticCustomerPhones;
