CREATE OR ALTER FUNCTION FN_GetLeagueStandings
(
    @LeagueID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        s.Position,
        c.Name AS ClubName,
        COALESCE(TRY_CAST(JSON_VALUE(s.Stats, '$.played') AS INT), 0)    AS Played,
        COALESCE(TRY_CAST(JSON_VALUE(s.Stats, '$.won') AS INT), 0)       AS Won,
        COALESCE(TRY_CAST(JSON_VALUE(s.Stats, '$.drawn') AS INT), 0)     AS Drawn,
        COALESCE(TRY_CAST(JSON_VALUE(s.Stats, '$.lost') AS INT), 0)      AS Lost,
        COALESCE(TRY_CAST(JSON_VALUE(s.Stats, '$.goal_diff') AS INT), 0) AS GD,
        COALESCE(TRY_CAST(JSON_VALUE(s.Stats, '$.points') AS INT), 0)    AS Points
    FROM dbo.Standings AS s
    INNER JOIN dbo.Clubs AS c
        ON c.ClubID = s.ClubID
    WHERE s.LeagueID = @LeagueID
);
GO

SELECT *
FROM FN_GetLeagueStandings(1)
ORDER BY Position ASC
