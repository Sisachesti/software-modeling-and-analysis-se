-- 1. Country
CREATE TABLE Countries (
    Country_Code VARCHAR(3) PRIMARY KEY,
    Name VARCHAR(64) NOT NULL,
    Image VARBINARY(MAX)
);

-- 2. League
CREATE TABLE Leagues (
    LeagueID INT PRIMARY KEY,
    Country_Code VARCHAR(3),
    Name VARCHAR(150) NOT NULL,
    Season VARCHAR(9) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Image VARBINARY(MAX),
    CONSTRAINT FK_League_Country FOREIGN KEY (Country_Code) REFERENCES Country(Country_Code),
	CONSTRAINT Date_Difference CHECK (Start_Date < End_Date)
);

-- 3. Club
CREATE TABLE Clubs (
    ClubID INT PRIMARY KEY,
    Country_Code VARCHAR(3),
    Name VARCHAR(150) NOT NULL,
    Image VARBINARY(MAX),
    Type VARCHAR(20),
    CONSTRAINT FK_Club_Country FOREIGN KEY (Country_Code) REFERENCES Country(Country_Code),
	CONSTRAINT Type_Club CHECK (Type IN ('Club', 'National'))
);

-- 4. Locations
CREATE TABLE Locations(
	LocationID INT PRIMARY KEY,
	Country_Code VARCHAR(3),
	City VARCHAR(50) NOT NULL,
	Street VARCHAR(50) NOT NULL,
	Number INT,
	CONSTRAINT FK_Location_Country FOREIGN KEY (Country_Code) REFERENCES Country(Country_Code)
)


-- 5. Stadium
CREATE TABLE Stadiums (
    StadiumID INT PRIMARY KEY,
    ClubID INT,
    Name VARCHAR(120) NOT NULL,
    LocationID INT,
    Capacity INT,
    CONSTRAINT FK_Stadium_Club FOREIGN KEY (ClubID) REFERENCES Club(ClubID),
	CONSTRAINT FK_Stadium_Location FOREIGN KEY (LocationID) REFERENCES Location(LocationID),
	CONSTRAINT Capacity_Positive_Number CHECK (Capacity > 0)
);

-- 6. Coach
CREATE TABLE Coaches (
    CoachID INT PRIMARY KEY,
	Country_Code VARCHAR(3) NOT NULL,
    ClubID INT,
    First_Name VARCHAR(30) NOT NULL,
    Last_Name VARCHAR(30) NOT NULL,
    Date_of_Birth DATE,
    [Stats] VARCHAR(MAX),
    CONSTRAINT FK_Coach_Club FOREIGN KEY (ClubID) REFERENCES Club(ClubID),
	CONSTRAINT FK_Coach_Country FOREIGN KEY (Country_Code) REFERENCES Country(Country_Code),
	CONSTRAINT JSON_Stats_Coach CHECK ([Stats] IS NULL OR ISJSON([Stats]) = 1)
);

-- 7. Player
CREATE TABLE Players (
    PlayerID INT PRIMARY KEY,
	ClubID INT NOT NULL,
    Country_Code VARCHAR(3) NOT NULL,
    First_Name VARCHAR(30) NOT NULL,
    Last_Name VARCHAR(30) NOT NULL,
    Date_Of_Birth DATE,
    Image VARBINARY(MAX),
    Position VARCHAR(50) NOT NULL,
    [Stats] VARCHAR(MAX),
    Status VARCHAR(10),
	Jersey_Number INT,
	CONSTRAINT FK_Player_Club FOREIGN KEY (ClubID) REFERENCES Club(ClubID),
    CONSTRAINT FK_Player_Country FOREIGN KEY (Country_Code) REFERENCES Country(Country_Code),
	CONSTRAINT JSON_Stats_Player CHECK ([Stats] IS NULL OR ISJSON([Stats]) = 1),
	CONSTRAINT Status_Type CHECK (Status IN ('Active', 'Inactive')),
	CONSTRAINT Number_Boundaries CHECK (Jersey_Number >= 0 AND Jersey_Number <= 99)
);

-- 8. Injury
CREATE TABLE Injuries (
    InjuryID INT PRIMARY KEY,
    PlayerID INT NOT NULL,
    Type VARCHAR(100) NOT NULL,
    CONSTRAINT FK_Injury_Player FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID)
);

-- 9. Transfer
CREATE TABLE Transfers (
    TransferID INT PRIMARY KEY,
    PlayerID INT NOT NULL,
    Date DATE,
    Type VARCHAR(10),
    From_Club INT,
    To_Club INT,
    Value DECIMAL(15, 2),
    CONSTRAINT FK_Transfer_Player FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID),
    CONSTRAINT FK_Transfer_From_Club FOREIGN KEY (From_Club) REFERENCES Club(ClubID),
    CONSTRAINT FK_Transfer_To_Club FOREIGN KEY (To_Club) REFERENCES Club(ClubID),
	CONSTRAINT Type_Transfer CHECK (Type IN ('Permanent', 'Loan'))
);


-- 10. Fixture
CREATE TABLE Fixtures (
    FixtureID INT PRIMARY KEY,
    Date DATETIME,
    Home_Team INT NOT NULL,
    Away_Team INT NOT NULL,
    Home_Team_Stats VARCHAR(MAX),
    Away_Team_Stats VARCHAR(MAX),
    CONSTRAINT FK_Fixture_Home_Team FOREIGN KEY (Home_Team) REFERENCES Club(ClubID),
    CONSTRAINT FK_Fixture_Away_Team FOREIGN KEY (Away_Team) REFERENCES Club(ClubID),
	CONSTRAINT JSON_Stats_Home_Team CHECK (Home_Team_Stats IS NULL OR ISJSON(Home_Team_Stats) = 1),
	CONSTRAINT JSON_Stats_Away_Team CHECK (Away_Team_Stats IS NULL OR ISJSON(Away_Team_Stats) = 1)
);

-- 11. Player_Fixture_Stats
CREATE TABLE Player_Fixture_Stats (
    FixtureID INT NOT NULL,
    PlayerID INT NOT NULL,
    [Stats] VARCHAR(MAX),
    PRIMARY KEY (FixtureID, PlayerID),
    CONSTRAINT FK_PFS_Fixture FOREIGN KEY (FixtureID) REFERENCES Fixture(FixtureID),
    CONSTRAINT FK_PFS_Player FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID),
	CONSTRAINT JSON_Stats_Player_Fixture CHECK ([Stats] IS NULL OR ISJSON([Stats]) = 1)
);

-- 12. User
CREATE TABLE [User] (
    UserID INT PRIMARY KEY,
    Email VARCHAR(255) NOT NULL UNIQUE,
    Password VARCHAR(255) NOT NULL UNIQUE
);

-- 13. Favourites
CREATE TABLE Favourites (
    UserID INT NOT NULL,
    ClubID INT NOT NULL,
    PRIMARY KEY (UserID, ClubID),
    CONSTRAINT FK_Favourites_User FOREIGN KEY (UserID) REFERENCES [User](UserID),
    CONSTRAINT FK_Favourites_Club FOREIGN KEY (ClubID) REFERENCES Clubs(ClubID)
);

-- 14. News
CREATE TABLE News (
    NewsID INT PRIMARY KEY,
    LeagueID INT,
    Title VARCHAR(255) NOT NULL,
    Content TEXT,
    Image VARCHAR(255),
    CONSTRAINT FK_News_League FOREIGN KEY (LeagueID) REFERENCES Leagues(LeagueID)
);

--15. Standings
CREATE TABLE Standings (
	ClubID INT NOT NULL,
	LeagueID INT NOT NULL,
	Position INT,
	[Stats] VARCHAR(MAX),
	CONSTRAINT FK_ClubID FOREIGN KEY (ClubID) REFERENCES Clubs(ClubID),
	CONSTRAINT FK_LeagueID FOREIGN KEY (LeagueID) REFERENCES Leagues(LeagueID),
	CONSTRAINT JSON_Stats_Club_Standing CHECK ([Stats] IS NULL OR ISJSON([Stats]) = 1)
)
