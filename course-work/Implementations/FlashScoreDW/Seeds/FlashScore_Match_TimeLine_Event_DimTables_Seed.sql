INSERT INTO dbo.Dim_Club (ClubID, Name, Country_Code)
SELECT
    c.ClubID,
    c.Name,
    c.Country_Code
FROM [FlashScore].[dbo].[Club] AS c
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Dim_Club AS dc WHERE dc.ClubID = c.ClubID
);

-- 1B. Dim_Player
INSERT INTO dbo.Dim_Player (PlayerID, First_Name, Last_Name, Position)
SELECT
    p.PlayerID,
    p.First_Name,
    p.Last_Name,
    p.Position
FROM [FlashScore].[dbo].[Player] AS p
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Dim_Player AS dp WHERE dp.PlayerID = p.PlayerID
);

-- 1C. Dim_Fixture
-- Adjust LeagueID / Season if your source Fixture table uses slightly different column names
INSERT INTO dbo.Dim_Fixture (FixtureID, LeagueID, HomeTeamID, AwayTeamID, MatchDate, Season)
SELECT
    f.FixtureID,
    f.LeagueID,
    f.Home_Team,
    f.Away_Team,
    f.[Date],
    COALESCE(l.Season, '2026-2027')
FROM [FlashScore].[dbo].[Fixture] AS f
LEFT JOIN [FlashScore].[dbo].[League] AS l
    ON l.LeagueID = f.LeagueID
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Dim_Fixture AS df WHERE df.FixtureID = f.FixtureID
);
