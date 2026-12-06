INSERT INTO DataWarehouse.Dim_Injury (InjuryID, Type, Severity)
SELECT
    inj.InjuryID,
    inj.[Type],
    NULL
FROM Injuries AS inj
WHERE NOT EXISTS (
    SELECT 1 FROM DataWarehouse.Dim_Injury AS di WHERE di.InjuryID = inj.InjuryID
);

WITH DateRange AS (
    SELECT
        CAST(MIN(f.[Date]) AS DATE) AS StartDate,
        CAST(MAX(f.[Date]) AS DATE) AS EndDate
    FROM Fixtures AS f
),
CalendarCTE AS (
    SELECT StartDate AS CalendarDate
    FROM DateRange
    WHERE StartDate IS NOT NULL
    UNION ALL
    SELECT DATEADD(DAY, 1, CalendarDate)
    FROM CalendarCTE
    WHERE CalendarDate < (SELECT EndDate FROM DateRange)
)
INSERT INTO DataWarehouse.Dim_Date (DateKey, CalendarDate, Season, Matchday)
SELECT
    CONVERT(INT, FORMAT(c.CalendarDate, 'yyyyMMdd')) AS DateKey,
    c.CalendarDate,
    CASE
        WHEN MONTH(c.CalendarDate) >= 7
            THEN CONCAT(YEAR(c.CalendarDate), '-', YEAR(c.CalendarDate) + 1)
        ELSE CONCAT(YEAR(c.CalendarDate) - 1, '-', YEAR(c.CalendarDate))
    END AS Season,
    NULL AS Matchday
FROM CalendarCTE AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM DataWarehouse.Dim_Date AS dd
    WHERE dd.DateKey = CONVERT(INT, FORMAT(c.CalendarDate, 'yyyyMMdd'))
)
OPTION (MAXRECURSION 0);
GO
