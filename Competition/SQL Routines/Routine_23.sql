/*
Routine 23 - Generate a large customer dataset
PURPOSE      : Generate 10,000 synthetic customers in dbo.SyntheticCustomers with one set-based INSERT...SELECT (no loops).
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Full name = first name + middle initial + surname. A number n (0 to 9999) is split into surname (n % 50), first name ((n / 50) % 20) and initial (n / 1000), which is one-to-one, so every full name is unique and each of the 50 surnames occurs exactly 200 times.
EXPECTED     : 10000 rows, 10000 distinct full names, 50 surnames with 200 rows each, no missing address values.
CLEANUP      : DESTRUCTIVE - the script drops dbo.SyntheticCustomerPhones and dbo.SyntheticCustomers if they exist. Drop commands are commented at the end.
*/
USE RentalLab;
GO
-- DESTRUCTIVE: drops existing copies (phones first because of the foreign key)
IF OBJECT_ID(N'dbo.SyntheticCustomerPhones') IS NOT NULL DROP TABLE dbo.SyntheticCustomerPhones;
IF OBJECT_ID(N'dbo.SyntheticCustomers')      IS NOT NULL DROP TABLE dbo.SyntheticCustomers;
GO
CREATE TABLE dbo.SyntheticCustomers
(
    SyntheticCustomerID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_SyntheticCustomers PRIMARY KEY,
    FirstName     NVARCHAR(40)  NOT NULL,
    MiddleInitial CHAR(1)       NOT NULL,
    LastName      NVARCHAR(40)  NOT NULL,
    FullName      NVARCHAR(90)  NOT NULL CONSTRAINT UQ_SyntheticCustomers_FullName UNIQUE,
    AddressLine   NVARCHAR(100) NOT NULL,
    City          NVARCHAR(60)  NOT NULL,
    StateProvince NVARCHAR(30)  NOT NULL,
    Country       NVARCHAR(40)  NOT NULL
);
GO

;WITH Digits AS (SELECT v.n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n)),
Tally AS (   -- numbers 0 to 9999
    SELECT a.n + 10*b.n + 100*c.n + 1000*d.n AS n
    FROM Digits a, Digits b, Digits c, Digits d
),
Surnames(Idx, Name) AS (SELECT * FROM (VALUES
 (0,N'Anderson'),(1,N'Bailey'),(2,N'Baker'),(3,N'Bennett'),(4,N'Brooks'),(5,N'Butler'),(6,N'Campbell'),(7,N'Carter'),(8,N'Coleman'),(9,N'Cooper'),
 (10,N'Cox'),(11,N'Diaz'),(12,N'Edwards'),(13,N'Evans'),(14,N'Fisher'),(15,N'Foster'),(16,N'Gray'),(17,N'Green'),(18,N'Griffin'),(19,N'Hall'),
 (20,N'Hayes'),(21,N'Henderson'),(22,N'Hughes'),(23,N'Jenkins'),(24,N'Kelly'),(25,N'Kennedy'),(26,N'Long'),(27,N'Morgan'),(28,N'Murphy'),(29,N'Myers'),
 (30,N'Nelson'),(31,N'Ortiz'),(32,N'Parker'),(33,N'Perry'),(34,N'Powell'),(35,N'Price'),(36,N'Reed'),(37,N'Reyes'),(38,N'Rivera'),(39,N'Russell'),
 (40,N'Sanders'),(41,N'Simmons'),(42,N'Stewart'),(43,N'Sullivan'),(44,N'Torres'),(45,N'Wallace'),(46,N'Ward'),(47,N'Watson'),(48,N'West'),(49,N'Wood')) s(Idx,Name)),
FirstNames(Idx, Name) AS (SELECT * FROM (VALUES
 (0,N'Aaron'),(1,N'Bella'),(2,N'Caleb'),(3,N'Dana'),(4,N'Ethan'),(5,N'Fiona'),(6,N'Gavin'),(7,N'Hannah'),(8,N'Isaac'),(9,N'Jenna'),
 (10,N'Kyle'),(11,N'Lena'),(12,N'Mason'),(13,N'Nora'),(14,N'Owen'),(15,N'Paige'),(16,N'Quinn'),(17,N'Riley'),(18,N'Sam'),(19,N'Tessa')) f(Idx,Name)),
Initials(Idx, Letter) AS (SELECT * FROM (VALUES
 (0,'A'),(1,'B'),(2,'C'),(3,'D'),(4,'E'),(5,'F'),(6,'G'),(7,'H'),(8,'J'),(9,'K')) i(Idx,Letter)),
Places(Idx, City, StateProv, Country) AS (SELECT * FROM (VALUES
 (0,N'Grand Rapids',N'MI',N'USA'),(1,N'Detroit',N'MI',N'USA'),(2,N'Chicago',N'IL',N'USA'),(3,N'Toledo',N'OH',N'USA'),
 (4,N'Lansing',N'MI',N'USA'),(5,N'Madison',N'WI',N'USA'),(6,N'Indianapolis',N'IN',N'USA'),(7,N'Minneapolis',N'MN',N'USA'),
 (8,N'Toronto',N'ON',N'Canada'),(9,N'Windsor',N'ON',N'Canada'),(10,N'Vancouver',N'BC',N'Canada'),(11,N'Calgary',N'AB',N'Canada')) p(Idx,City,StateProv,Country))
INSERT dbo.SyntheticCustomers (FirstName, MiddleInitial, LastName, FullName, AddressLine, City, StateProvince, Country)
SELECT  f.Name, i.Letter, s.Name,
        f.Name + N' ' + i.Letter + N'. ' + s.Name,
        CAST(100 + (t.n % 900) AS NVARCHAR(10)) + N' Main St',
        p.City, p.StateProv, p.Country
FROM    Tally t, Surnames s, FirstNames f, Initials i, Places p
WHERE   s.Idx  = t.n % 50
  AND   f.Idx  = (t.n / 50) % 20
  AND   i.Idx  = t.n / 1000
  AND   p.Idx  = (t.n / 7) % 12
ORDER BY t.n;
GO

-- Validation queries
-- Row count
SELECT COUNT(*) AS TotalRows FROM dbo.SyntheticCustomers;

-- Full-name uniqueness
SELECT COUNT(*) AS TotalRows, COUNT(DISTINCT FullName) AS DistinctFullNames,
       COUNT(*) - COUNT(DISTINCT FullName) AS DuplicateNames
FROM   dbo.SyntheticCustomers;

-- Surnames that occur 100-249 times
SELECT COUNT(*) AS SurnamesWith100To249Rows
FROM  (SELECT LastName FROM dbo.SyntheticCustomers GROUP BY LastName HAVING COUNT(*) BETWEEN 100 AND 249) q;

-- Missing address values
SELECT COUNT(*) AS RowsMissingAddressData
FROM   dbo.SyntheticCustomers
WHERE  AddressLine IS NULL OR City IS NULL OR StateProvince IS NULL OR Country IS NULL;

-- Sample rows
SELECT TOP (10) * FROM dbo.SyntheticCustomers ORDER BY SyntheticCustomerID;
GO

/* Cleanup (commented out) - DESTRUCTIVE
DROP TABLE dbo.SyntheticCustomerPhones;
DROP TABLE dbo.SyntheticCustomers;
*/
