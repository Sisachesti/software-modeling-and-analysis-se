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
