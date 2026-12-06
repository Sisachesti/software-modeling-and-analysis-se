WITH GoalEvents AS (
    SELECT
        pfs.FixtureID,
        p.ClubID,
        pfs.PlayerID,
        TRY_CAST(ge.assisted_by_player_id AS INT) AS RelatedPlayerID,
        'GOAL' AS EventType,
        COALESCE(TRY_CAST(ge.minute AS SMALLINT), 0) AS EventMinute,
        COALESCE(TRY_CAST(ge.stoppage_minute AS TINYINT), 0) AS StoppageMinute,
        CAST(1.00 AS DECIMAL(6, 2)) AS EventValue,
        JSON_QUERY(ge.raw_json) AS EventDetail
    FROM Player_Fixture_Stats AS pfs
    INNER JOIN Players AS p
        ON p.PlayerID = pfs.PlayerID
    INNER JOIN DataWarehouse.Dim_Fixture AS df
        ON df.FixtureID = pfs.FixtureID
    CROSS APPLY OPENJSON(pfs.Stats, '$.goal_events')
    WITH (
        minute                SMALLINT     '$.minute',
        stoppage_minute       TINYINT      '$.stoppage_minute',
        assisted_by_player_id INT          '$.assisted_by_player_id',
        raw_json              NVARCHAR(MAX) '$' AS JSON
    ) AS ge
    WHERE p.ClubID IS NOT NULL
      AND ge.minute IS NOT NULL
),
AssistEvents AS (
    SELECT
        pfs.FixtureID,
        p.ClubID,
        pfs.PlayerID,
        TRY_CAST(ae.assisted_player_id AS INT) AS RelatedPlayerID,
        'ASSIST' AS EventType,
        COALESCE(TRY_CAST(ae.minute AS SMALLINT), 0) AS EventMinute,
        COALESCE(TRY_CAST(ae.stoppage_minute AS TINYINT), 0) AS StoppageMinute,
        CAST(1.00 AS DECIMAL(6, 2)) AS EventValue,
        JSON_QUERY(ae.raw_json) AS EventDetail
    FROM [FlashScore].[dbo].[Player_Fixture_Stats] AS pfs
    INNER JOIN Players AS p
        ON p.PlayerID = pfs.PlayerID
    INNER JOIN DataWarehouse.Dim_Fixture AS df
        ON df.FixtureID = pfs.FixtureID
    CROSS APPLY OPENJSON(pfs.Stats, '$.assist_events')
    WITH (
        minute             SMALLINT      '$.minute',
        stoppage_minute    TINYINT       '$.stoppage_minute',
        assisted_player_id INT           '$.assisted_player_id',
        raw_json           NVARCHAR(MAX) '$' AS JSON
    ) AS ae
    WHERE p.ClubID IS NOT NULL
      AND ae.minute IS NOT NULL
),
AllTimelineEvents AS (
    SELECT * FROM GoalEvents
    UNION ALL
    SELECT * FROM AssistEvents
)
INSERT INTO DataWarehouse.Fact_Match_Timeline_Event (
    FixtureID,
    ClubID,
    PlayerID,
    RelatedPlayerID,
    EventType,
    EventMinute,
    StoppageMinute,
    EventValue,
    EventDetail
)
SELECT
    ate.FixtureID,
    ate.ClubID,
    ate.PlayerID,
    -- Guard against FK failure if a RelatedPlayerID isn't present in Dim_Player
    CASE
        WHEN dp.PlayerID IS NOT NULL THEN ate.RelatedPlayerID
        ELSE NULL
    END AS RelatedPlayerID,
    ate.EventType,
    ate.EventMinute,
    ate.StoppageMinute,
    ate.EventValue,
    ate.EventDetail
FROM AllTimelineEvents AS ate
LEFT JOIN DataWarehouse.Dim_Player AS dp
    ON dp.PlayerID = ate.RelatedPlayerID
WHERE NOT EXISTS (
    SELECT 1
    FROM DataWarehouse.Fact_Match_Timeline_Event AS e
    WHERE e.FixtureID        = ate.FixtureID
      AND e.ClubID           = ate.ClubID
      AND e.PlayerID         = ate.PlayerID
      AND COALESCE(e.RelatedPlayerID, -1) = COALESCE(
          CASE WHEN dp.PlayerID IS NOT NULL THEN ate.RelatedPlayerID ELSE NULL END,
          -1
      )
      AND e.EventType        = ate.EventType
      AND e.EventMinute      = ate.EventMinute
      AND e.StoppageMinute = ate.StoppageMinute
);
GO
