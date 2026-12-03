

CREATE OR ALTER TRIGGER trg_PlayerFixtureStats_SyncFixture
ON Player_Fixture_Stats
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

	-- Create a Virtual Table for aggregating Fixture's Home/Away team's stats
    DECLARE @AggregatedStats TABLE (
        FixtureID INT NOT NULL,
        ClubID INT NOT NULL,
        total_goals INT NOT NULL,
        total_shots_on_target INT NOT NULL,
        total_shots_off_target INT NOT NULL,
        total_yellow_cards INT NOT NULL,
        total_red_cards INT NOT NULL,
        PRIMARY KEY (FixtureID, ClubID)
    );

	-- CTE for getting the rows that were inserted/updated + the deleted rows with unique UNION (ClubID is needed to get Home or Away team in the fixture)
    WITH AffectedPairs AS (
        SELECT i.FixtureID, p.ClubID
        FROM inserted AS i
        INNER JOIN Players AS p ON p.PlayerID = i.PlayerID
        WHERE p.ClubID IS NOT NULL

        UNION

        SELECT d.FixtureID, p.ClubID
        FROM deleted AS d
        INNER JOIN Players AS p ON p.PlayerID = d.PlayerID
        WHERE p.ClubID IS NOT NULL
    )

	-- Get the total (summed up) values from all players' stats for the exact Fixture's Home/Away team
    INSERT INTO @AggregatedStats (
        FixtureID,
        ClubID,
        total_goals,
        total_shots_on_target,
        total_shots_off_target,
        total_yellow_cards,
        total_red_cards
    )
    SELECT
        ap.FixtureID,
        ap.ClubID,
		-- If the JSON value is null, convert it to a 0 as INT, if value exists, gets the total from existing PFS row
        SUM(COALESCE(TRY_CAST(JSON_VALUE(pfs.Stats, '$.goals') AS INT), 0)),
        SUM(COALESCE(TRY_CAST(JSON_VALUE(pfs.Stats, '$.shots_on_target') AS INT), 0)),
        SUM(COALESCE(TRY_CAST(JSON_VALUE(pfs.Stats, '$.shots_off_target') AS INT), 0)),
        SUM(COALESCE(TRY_CAST(JSON_VALUE(pfs.Stats, '$.yellow_cards') AS INT), 0)),
        SUM(COALESCE(TRY_CAST(JSON_VALUE(pfs.Stats, '$.red_cards') AS INT), 0))
    FROM AffectedPairs AS ap
    LEFT JOIN (
        Player_Fixture_Stats AS pfs
        INNER JOIN Players AS p ON p.PlayerID = pfs.PlayerID
    )
        ON pfs.FixtureID = ap.FixtureID
       AND p.ClubID = ap.ClubID
    GROUP BY ap.FixtureID, ap.ClubID;

	-- Updatind the Home/Away team's stats by nesting JSON_MODIFY (since the SP doesn't support multiple changes in one call)
    UPDATE f
    SET f.Home_Team_Stats = JSON_MODIFY(
        JSON_MODIFY(
            JSON_MODIFY(
                JSON_MODIFY(
                    JSON_MODIFY(
                        COALESCE(
                            NULLIF(f.Home_Team_Stats, ''),
                            '{"goals":0,"expected_goals_xg":0,"possession_pct":0,"shots_total":0,"shots_on_target":0,"shots_off_target":0,"blocked_shots":0,"corners":0,"fouls":0,"offsides":0,"yellow_cards":0,"red_cards":0,"passes_completed":0,"pass_accuracy_pct":0,"big_chances":0,"big_chances_missed":0}'
                        ),
                        '$.goals', agg.total_goals
                    ),
                    '$.shots_on_target', agg.total_shots_on_target
                ),
                '$.shots_off_target', agg.total_shots_off_target
            ),
            '$.yellow_cards', agg.total_yellow_cards
        ),
        '$.red_cards', agg.total_red_cards
    )
    FROM Fixtures AS f
    INNER JOIN @AggregatedStats AS agg
        ON agg.FixtureID = f.FixtureID
       AND agg.ClubID = f.Home_Team;

    UPDATE f
    SET f.Away_Team_Stats = JSON_MODIFY(
        JSON_MODIFY(
            JSON_MODIFY(
                JSON_MODIFY(
                    JSON_MODIFY(
                        COALESCE(
                            NULLIF(f.Away_Team_Stats, ''),
                            '{"goals":0,"expected_goals_xg":0,"possession_pct":0,"shots_total":0,"shots_on_target":0,"shots_off_target":0,"blocked_shots":0,"corners":0,"fouls":0,"offsides":0,"yellow_cards":0,"red_cards":0,"passes_completed":0,"pass_accuracy_pct":0,"big_chances":0,"big_chances_missed":0}'
                        ),
                        '$.goals', agg.total_goals
                    ),
                    '$.shots_on_target', agg.total_shots_on_target
                ),
                '$.shots_off_target', agg.total_shots_off_target
            ),
            '$.yellow_cards', agg.total_yellow_cards
        ),
        '$.red_cards', agg.total_red_cards
    )
    FROM Fixtures AS f
    INNER JOIN @AggregatedStats AS agg
        ON agg.FixtureID = f.FixtureID
       AND agg.ClubID = f.Away_Team;
END;
GO
