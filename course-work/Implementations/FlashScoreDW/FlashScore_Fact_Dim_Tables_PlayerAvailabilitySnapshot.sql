CREATE TABLE DataWarehouse.Dim_Date (
    DateKey     INT         NOT NULL,
    CalendarDate DATE       NOT NULL,
    Season       VARCHAR(20) NOT NULL,
    Matchday     INT         NULL,
    CONSTRAINT PK_Dim_Date PRIMARY KEY CLUSTERED (DateKey)
);
GO

CREATE TABLE DataWarehouse.Dim_Injury (
    InjuryID INT           NOT NULL,
    Type     VARCHAR(100)  NOT NULL,
    Severity VARCHAR(30)   NULL,
    CONSTRAINT PK_Dim_Injury PRIMARY KEY CLUSTERED (InjuryID)
);
GO

CREATE TABLE DataWarehouse.Fact_Player_Availability_Snapshot (
    DateKey            INT         NOT NULL,
    PlayerID           INT         NOT NULL,
    ClubID             INT         NOT NULL,
    InjuryID           INT         NULL,
    AvailabilityStatus VARCHAR(20) NOT NULL, -- 'FIT', 'INJURED', 'SUSPENDED', 'DOUBTFUL'
    DaysOutCumulative  SMALLINT    NOT NULL CONSTRAINT DF_FPAS_DaysOut DEFAULT (0),
    ExpectedReturnDate DATE        NULL,
    IsMatchFitFlag     BIT         NOT NULL CONSTRAINT DF_FPAS_FitFlag DEFAULT (1),

    CONSTRAINT PK_Fact_Player_Availability_Snapshot PRIMARY KEY CLUSTERED (DateKey, PlayerID),
    CONSTRAINT FK_FPAS_Date FOREIGN KEY (DateKey) REFERENCES DataWarehouse.Dim_Date (DateKey),
    CONSTRAINT FK_FPAS_Player FOREIGN KEY (PlayerID) REFERENCES DataWarehouse.Dim_Player (PlayerID),
    CONSTRAINT FK_FPAS_Club FOREIGN KEY (ClubID) REFERENCES DataWarehouse.Dim_Club (ClubID),
    CONSTRAINT FK_FPAS_Injury FOREIGN KEY (InjuryID) REFERENCES DataWarehouse.Dim_Injury (InjuryID)
);
GO
