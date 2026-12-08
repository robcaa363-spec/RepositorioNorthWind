CREATE   PROCEDURE [dbo].[DW_MergeDimDate]
     @StartDate DATE = '2020-01-01',
     @EndDate   DATE = '2035-12-31'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Inserted INT = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        ;WITH Dates AS (
            SELECT @StartDate AS FullDate
            UNION ALL
            SELECT DATEADD(DAY, 1, FullDate) FROM Dates WHERE FullDate < @EndDate
        )
        INSERT INTO dbo.Dim_Date
            (DateKey, FullDate, CalendarYear, CalendarQuarter, MonthNumber, MonthName,
             DayOfMonth, DayOfWeek, DayName, WeekOfYear, IsWeekend, YearMonth)
        SELECT
            YEAR(d.FullDate) * 10000 + MONTH(d.FullDate) * 100 + DAY(d.FullDate),
            d.FullDate,
            YEAR(d.FullDate),
            DATEPART(QUARTER, d.FullDate),
            MONTH(d.FullDate),
            CHOOSE(MONTH(d.FullDate), 'January','February','March','April','May','June',
                                      'July','August','September','October','November','December'),
            DAY(d.FullDate),
            (DATEDIFF(DAY, '19000101', d.FullDate) % 7) + 1,
            CHOOSE((DATEDIFF(DAY, '19000101', d.FullDate) % 7) + 1,
                   'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'),
            DATEPART(ISO_WEEK, d.FullDate),
            CASE WHEN (DATEDIFF(DAY, '19000101', d.FullDate) % 7) + 1 >= 6 THEN 1 ELSE 0 END,
            FORMAT(d.FullDate, 'yyyy-MM')
        FROM Dates d
        WHERE NOT EXISTS (
            SELECT 1 FROM dbo.Dim_Date x
            WHERE x.DateKey = YEAR(d.FullDate) * 10000 + MONTH(d.FullDate) * 100 + DAY(d.FullDate)
        )
        OPTION (MAXRECURSION 0);

        SET @Inserted = @@ROWCOUNT;

        COMMIT TRANSACTION;
        PRINT CONCAT('DW_MergeDimDate: ', @Inserted, ' date(s) inserted');
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END

GO
