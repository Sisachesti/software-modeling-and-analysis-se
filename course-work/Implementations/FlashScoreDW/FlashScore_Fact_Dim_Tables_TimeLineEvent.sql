CREATE TABLE dbo.Fact_Match_Timeline_Event (
    TimelineEventID  BIGINT IDENTITY(1,1) NOT NULL,
    FixtureID        INT                  NOT NULL,
    ClubID           INT                  NOT NULL,
    PlayerID         INT                  NOT NULL,
    RelatedPlayerID  INT                  NULL,
    EventType        VARCHAR(30)          NOT NULL,
    EventMinute      SMALLINT             NOT NULL,
    StoppageMinute   TINYINT              NOT NULL CONSTRAINT DF_FMTE_Stoppage DEFAULT (0),
    EventValue       DECIMAL(6, 2)        NOT NULL CONSTRAINT DF_FMTE_Value DEFAULT (1.00),
    EventDetail      NVARCHAR(MAX)        NULL,
    CreatedAt        DATETIME2(0)         NOT NULL CONSTRAINT DF_FMTE_CreatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Fact_Match_Timeline_Event PRIMARY KEY CLUSTERED (TimelineEventID),
    CONSTRAINT FK_FMTE_Fixture FOREIGN KEY (FixtureID) REFERENCES dbo.Dim_Fixture (FixtureID),
    CONSTRAINT FK_FMTE_Club FOREIGN KEY (ClubID) REFERENCES dbo.Dim_Club (ClubID),
    CONSTRAINT FK_FMTE_Player FOREIGN KEY (PlayerID) REFERENCES dbo.Dim_Player (PlayerID),
    CONSTRAINT FK_FMTE_RelatedPlayer FOREIGN KEY (RelatedPlayerID) REFERENCES dbo.Dim_Player (PlayerID),
    CONSTRAINT CHK_FMTE_Minute CHECK (EventMinute BETWEEN 0 AND 130),
    CONSTRAINT CHK_FMTE_Json CHECK (EventDetail IS NULL OR ISJSON(EventDetail) = 1)
    CONSTRAINT CHK_FMTE_EventType CHECK (EventType IN ('GOAL', 'ASSIST', 'YELLOW_CARD', 'RED_CARD', 'SUB_IN', 'SHOT'))
);
GO

CREATE TABLE DataWarehouse.Dim_Fixture (
    FixtureID  INT          NOT NULL,
    LeagueID   INT          NOT NULL,
    HomeTeamID INT          NOT NULL,
    AwayTeamID INT          NOT NULL,
    MatchDate  DATETIME2(0) NOT NULL,
    Season     VARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Dim_Fixture PRIMARY KEY CLUSTERED (FixtureID)
);
GO

CREATE TABLE DataWarehouse.Dim_Club (
    ClubID       INT           NOT NULL,
    Name         NVARCHAR(150) NOT NULL,
    Country_Code VARCHAR(10)   NOT NULL,
    CONSTRAINT PK_Dim_Club PRIMARY KEY CLUSTERED (ClubID)
);
GO

CREATE TABLE DataWarehouse.Dim_Player (
    PlayerID   INT           NOT NULL,
    First_Name NVARCHAR(100) NOT NULL,
    Last_Name  NVARCHAR(100) NOT NULL,
    Position   VARCHAR(30)   NULL,
    CONSTRAINT PK_Dim_Player PRIMARY KEY CLUSTERED (PlayerID)
);
GO
