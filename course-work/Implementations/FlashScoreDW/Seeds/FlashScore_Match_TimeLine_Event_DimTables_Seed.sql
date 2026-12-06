INSERT INTO DataWarehouse.Dim_Club (ClubID, Name, Country_Code)
SELECT
    c.ClubID,
    c.Name,
    c.Country_Code
FROM Clubs AS c
WHERE NOT EXISTS (
    SELECT 1 FROM DataWarehouse.Dim_Club AS dc WHERE dc.ClubID = c.ClubID
);

INSERT INTO DataWarehouse.Dim_Player (PlayerID, First_Name, Last_Name, Position)
SELECT
    p.PlayerID,
    p.First_Name,
    p.Last_Name,
    p.Position
FROM Players AS p
WHERE NOT EXISTS (
    SELECT 1 FROM DataWarehouse.Dim_Player AS dp WHERE dp.PlayerID = p.PlayerID
);

INSERT INTO DataWarehouse.Dim_Fixture (FixtureID, LeagueID, HomeTeamID, AwayTeamID, MatchDate, Season)
SELECT
    f.FixtureID,
    f.LeagueID,
    f.Home_Team,
    f.Away_Team,
    f.[Date],
    COALESCE(l.Season, '2026-2027')
FROM Fixtures AS f
LEFT JOIN Leagues AS l
    ON l.LeagueID = f.LeagueID
WHERE NOT EXISTS (
    SELECT 1 FROM DataWarehouse.Dim_Fixture AS df WHERE df.FixtureID = f.FixtureID
);
