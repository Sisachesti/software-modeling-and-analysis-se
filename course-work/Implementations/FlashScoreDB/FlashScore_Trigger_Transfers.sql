CREATE OR ALTER TRIGGER trg_Transfer_UpdatePlayerClub
ON Transfers
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Update Player.ClubID to the new club for each transferred player
    -- Using the latest transfer row per PlayerID if multiple rows are inserted in one batch
    WITH LatestTransfers AS (
        SELECT
            i.PlayerID,
            i.To_Club,
			-- ROW_NUMBER() WF for getting all the transfers for the same player in one insert
            ROW_NUMBER() OVER (PARTITION BY i.PlayerID ORDER BY i.Date DESC, i.TransferID DESC) AS Latest_Transfer_Player
        FROM inserted AS i
        WHERE i.PlayerID IS NOT NULL
          AND i.To_Club IS NOT NULL
    )

    UPDATE p
    SET p.ClubID = lt.To_Club
    FROM Players AS p
    INNER JOIN LatestTransfers AS lt
        ON lt.PlayerID = p.PlayerID
       AND lt.Latest_Transfer_Player = 1;
END;
GO
