CREATE OR ALTER PROCEDURE dbo.usp_RecalculateLeagueStandings
    @LeagueID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Extract Home/Away team outcomes for fixtures belonging to @LeagueID
    WITH MatchResults AS (
        SELECT
            f.FixtureID,
            f.Home_Team AS ClubID,
            COALESCE(TRY_CAST(JSON_VALUE(f.Home_Team_Stats, '$.goals') AS INT), 0) AS goals_for,
            COALESCE(TRY_CAST(JSON_VALUE(f.Away_Team_Stats, '$.goals') AS INT), 0) AS goals_against
        FROM Fixtures AS f
        WHERE f.LeagueID = @LeagueID
          AND f.Home_Team IS NOT NULL
          AND f.Home_Team_Stats IS NOT NULL
          AND f.Away_Team_Stats IS NOT NULL

        UNION ALL

        SELECT
            f.FixtureID,
            f.Away_Team AS ClubID,
            COALESCE(TRY_CAST(JSON_VALUE(f.Away_Team_Stats, '$.goals') AS INT), 0) AS goals_for,
            COALESCE(TRY_CAST(JSON_VALUE(f.Home_Team_Stats, '$.goals') AS INT), 0) AS goals_against
        FROM Fixtures AS f
        WHERE f.LeagueID = @LeagueID
          AND f.Away_Team IS NOT NULL
          AND f.Home_Team_Stats IS NOT NULL
          AND f.Away_Team_Stats IS NOT NULL
    ),
    -- Aggregate W/D/L, goals, goal difference, and points per ClubID in @LeagueID
    ClubTotals AS (
        SELECT
            s.ClubID,
            COUNT(mr.FixtureID) AS played,
            SUM(CASE WHEN mr.goals_for > mr.goals_against THEN 1 ELSE 0 END) AS won,
            SUM(CASE WHEN mr.goals_for = mr.goals_against THEN 1 ELSE 0 END) AS drawn,
            SUM(CASE WHEN mr.goals_for < mr.goals_against THEN 1 ELSE 0 END) AS lost,
            SUM(mr.goals_for) AS goals_for,
            SUM(mr.goals_against) AS goals_against,
            SUM(mr.goals_for - mr.goals_against) AS goal_diff,
            SUM(
                CASE
                    WHEN mr.goals_for > mr.goals_against THEN 3
                    WHEN mr.goals_for = mr.goals_against THEN 1
                    ELSE 0
                END
            ) AS points
        FROM [FlashScore].[dbo].[Standings] AS s
        LEFT JOIN MatchResults AS mr
            ON mr.ClubID = s.ClubID
        WHERE s.LeagueID = @LeagueID
        GROUP BY s.ClubID
    ),
    -- Rank clubs within @LeagueID by Points, Goal Difference, Goals For, then Club Name
    RankedStandings AS (
        SELECT
            ct.ClubID,
            ROW_NUMBER() OVER (
                ORDER BY
                    ct.points DESC,
                    ct.goal_diff DESC,
                    ct.goals_for DESC,
                    c.Name ASC
            ) AS new_position,
            ct.played,
            ct.won,
            ct.drawn,
            ct.lost,
            ct.goals_for,
            ct.goals_against,
            ct.goal_diff,
            ct.points
        FROM ClubTotals AS ct
        INNER JOIN Clubs AS c
            ON c.ClubID = ct.ClubID
    )
    -- Update the exact (ClubID, LeagueID) row in Standings
    UPDATE s
    SET
        s.Position = rs.new_position,
        s.Stats = JSON_MODIFY(
            JSON_MODIFY(
                JSON_MODIFY(
                    JSON_MODIFY(
                        JSON_MODIFY(
                            JSON_MODIFY(
                                JSON_MODIFY(
                                    JSON_MODIFY(
                                        COALESCE(
                                            NULLIF(s.Stats, ''),
                                            '{"played":0,"won":0,"drawn":0,"lost":0,"goals_for":0,"goals_against":0,"goal_diff":0,"points":0}'
                                        ),
                                        '$.played', rs.played
                                    ),
                                    '$.won', rs.won
                                ),
                                '$.drawn', rs.drawn
                            ),
                            '$.lost', rs.lost
                        ),
                        '$.goals_for', rs.goals_for
                    ),
                    '$.goals_against', rs.goals_against
                ),
                '$.goal_diff', rs.goal_diff
            ),
            '$.points', rs.points
        )
    FROM [FlashScore].[dbo].[Standings] AS s
    INNER JOIN RankedStandings AS rs
        ON rs.ClubID = s.ClubID
    WHERE s.LeagueID = @LeagueID;
END;
GO

EXEC usp_RecalculateLeagueStandings @LeagueID = 1;
