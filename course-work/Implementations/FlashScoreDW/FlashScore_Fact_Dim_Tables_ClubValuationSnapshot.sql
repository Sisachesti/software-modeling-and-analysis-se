-- Fact Table
CREATE TABLE DataWarehouse.Fact_Club_Valuation_Snapshot (
    DateKey                 INT            NOT NULL,
    ClubID                  INT            NOT NULL,
    LeagueID                INT            NOT NULL,
    Country_Code            VARCHAR(10)    NOT NULL,
    Currency_Code           CHAR(3)        NOT NULL CONSTRAINT DF_FCVS_Currency DEFAULT ('EUR'),
    EstimatedSquadValue     DECIMAL(16, 2) NOT NULL,
    TransferSpendSeasonYTD  DECIMAL(16, 2) NOT NULL CONSTRAINT DF_FCVS_Spend DEFAULT (0.00),
    TransferIncomeSeasonYTD DECIMAL(16, 2) NOT NULL CONSTRAINT DF_FCVS_Income DEFAULT (0.00),
    NetTransferBalanceYTD   AS (TransferIncomeSeasonYTD - TransferSpendSeasonYTD) PERSISTED,
    AverageSquadAge         DECIMAL(4, 1)  NULL,
    SquadSize               SMALLINT       NULL,
    ValuationMetadata       NVARCHAR(MAX)  NULL,
    CapturedAt              DATETIME2(0)   NOT NULL CONSTRAINT DF_FCVS_CapturedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Fact_Club_Valuation_Snapshot PRIMARY KEY CLUSTERED (DateKey, ClubID),

    CONSTRAINT FK_FCVS_Date FOREIGN KEY (DateKey)
        REFERENCES DataWarehouse.Dim_Date (DateKey),

    CONSTRAINT FK_FCVS_Club FOREIGN KEY (ClubID)
        REFERENCES DataWarehouse.Dim_Club (ClubID),

    CONSTRAINT FK_FCVS_League FOREIGN KEY (LeagueID)
        REFERENCES DataWarehouse.Dim_League (LeagueID),

    CONSTRAINT FK_FCVS_Country FOREIGN KEY (Country_Code)
        REFERENCES DataWarehouse.Dim_Country (Country_Code),

    CONSTRAINT CHK_FCVS_NonNegative CHECK (
        EstimatedSquadValue >= 0
        AND TransferSpendSeasonYTD >= 0
        AND TransferIncomeSeasonYTD >= 0
    ),

    CONSTRAINT CHK_FCVS_Json CHECK (
        ValuationMetadata IS NULL OR ISJSON(ValuationMetadata) = 1
    )
);
GO

CREATE NONCLUSTERED INDEX IX_Fact_Club_Valuation_Snapshot_League_Date
    ON DataWarehouse.Fact_Club_Valuation_Snapshot (LeagueID, DateKey)
    INCLUDE (ClubID, EstimatedSquadValue, NetTransferBalanceYTD);
GO


-- Dimension Tables
CREATE TABLE DataWarehouse.Dim_Country (
    Country_Code VARCHAR(10)   NOT NULL,
    Name         VARCHAR(100) NOT NULL,
    Image        VARBINARY(MAX) NULL,
    CONSTRAINT PK_Dim_Country PRIMARY KEY CLUSTERED (Country_Code)
);
GO

CREATE TABLE DataWarehouse.Dim_League (
    LeagueID     INT           NOT NULL,
    Country_Code VARCHAR(10)   NOT NULL,
    Name         VARCHAR(150) NOT NULL,
    Season       VARCHAR(20)   NOT NULL,
    Start_Date   DATE          NULL,
    End_Date     DATE          NULL,
    CONSTRAINT PK_Dim_League PRIMARY KEY CLUSTERED (LeagueID),
    CONSTRAINT FK_Dim_League_Country FOREIGN KEY (Country_Code)
        REFERENCES dbo.Dim_Country (Country_Code)
);
GO

CREATE TABLE DataWarehouse.Dim_Club (
    ClubID       INT           NOT NULL,
    Country_Code VARCHAR(10)   NOT NULL,
    Name         VARCHAR(150) NOT NULL,
    Type         VARCHAR(50)   NULL, 
    CONSTRAINT PK_Dim_Club PRIMARY KEY CLUSTERED (ClubID),
    CONSTRAINT FK_Dim_Club_Country FOREIGN KEY (Country_Code)
        REFERENCES dbo.Dim_Country (Country_Code)
    CONSTRAINT Type_Allowed_Values CHECK (Type IN ('Club', 'National'))
);
GO

CREATE TABLE DataWarehouse.Dim_Date (
    DateKey      INT         NOT NULL, 
    CalendarDate DATE        NOT NULL,
    Season       VARCHAR(20) NOT NULL,
    MonthNumber  TINYINT     NOT NULL,
    Quarter      TINYINT     NOT NULL,
    CONSTRAINT PK_Dim_Date PRIMARY KEY CLUSTERED (DateKey)
);
GO
