/* 
Routine 09 - Monthly rental summary
PURPOSE      : Rental count and total agreed charges by year and month of the rental START date.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : Grouping on YEAR and MONTH separately keeps January 2026 and January 2027 apart. COUNT(DISTINCT RentalID) prevents multi-item rentals being counted more than once. Charges are assigned to the start month.
EXPECTED     : After Routine 01: 2026-01 3/593.00; 02 2/375.00; 03 3/801.00; 04 3/251.00; 05 3/1011.00; 06 6/2205.00 (total 20 rentals, 5236.00).
CLEANUP      : None
*/
USE RentalLab;
GO

SELECT  YEAR(x.StartDate)             AS RentalYear,
        MONTH(x.StartDate)            AS RentalMonth,
        COUNT(DISTINCT x.RentalID)    AS RentalCount,
        SUM(x.AgreedCharge)           AS TotalAgreedCharges
FROM    dbo.vw_RentalItemCharges x
GROUP BY YEAR(x.StartDate), MONTH(x.StartDate)
ORDER BY RentalYear, RentalMonth;
