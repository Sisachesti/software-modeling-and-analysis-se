INSERT INTO Player (
    PlayerID, ClubID, Country_Code, First_Name, Last_Name,
    Date_Of_Birth, Number, Image, Position, Stats, Status
)
VALUES
-- ==========================================
-- NOTTINGHAM FOREST STARTERS (ClubID = 17)
-- ==========================================
(1701, 17, 'BEL', 'Matz',     'Sels',        '1992-02-26', 26, NULL, 'GK',  NULL, 'Active'),
(1702, 17, 'BRA', 'Jair',     'Cunha',       '2005-03-07', 23, NULL, 'DEF', NULL, 'Active'),
(1703, 17, 'SRB', 'Nikola',   'Milenković',  '1997-10-12', 31, NULL, 'DEF', NULL, 'Active'),
(1704, 17, 'BRA', 'Murillo',  '',            '2002-07-04',  5, NULL, 'DEF', NULL, 'Active'),
(1705, 17, 'COL', 'Daniel',   'Muñoz',       '1996-05-26',  2, NULL, 'DEF', NULL, 'Active'),
(1706, 17, 'ENG', 'James',    'McAtee',      '2002-10-18', 24, NULL, 'MID', NULL, 'Active'),
(1707, 17, 'AUT', 'Xaver',    'Schlager',    '1997-09-28', 24, NULL, 'MID', NULL, 'Active'),
(1708, 17, 'WAL', 'Neco',     'Williams',    '2001-04-13',  7, NULL, 'MID', NULL, 'Active'),
(1709, 17, 'ENG', 'Morgan',   'Gibbs-White', '2000-01-27', 10, NULL, 'FWD', NULL, 'Active'),
(1710, 17, 'BRA', 'Igor',     'Jesus',       '2001-02-25', 19, NULL, 'FWD', NULL, 'Active'),
(1711, 17, 'ENG', 'Liam',     'Delap',       '2003-02-08',  9, NULL, 'FWD', NULL, 'Active'),

-- ==========================================
-- CHELSEA STARTERS (ClubID = 7)
-- ==========================================
(701,  7, 'ARG', 'Emiliano', 'Martínez',    '1992-09-02',  1, NULL, 'GK',  NULL, 'Active'),
(702,  7, 'ENG', 'Josh',     'Acheampong',  '2006-05-05', 34, NULL, 'DEF', NULL, 'Active'),
(703,  7, 'FRA', 'Wesley',   'Fofana',      '2000-12-17', 29, NULL, 'DEF', NULL, 'Active'),
(704,  7, 'ECU', 'Moisés',   'Caicedo',     '2001-11-02', 25, NULL, 'MID', NULL, 'Active'),
(705,  7, 'ECU', 'Kendry',   'Páez',        '2007-05-04', 16, NULL, 'MID', NULL, 'Active'),
(706,  7, 'BEL', 'Roméo',    'Lavia',       '2004-01-06', 45, NULL, 'MID', NULL, 'Active'),
(707,  7, 'ENG', 'Jordan',   'Henderson',   '1990-06-17',  6, NULL, 'MID', NULL, 'Active'),
(708,  7, 'PRT', 'Pedro',    'Neto',        '2000-03-09',  7, NULL, 'FWD', NULL, 'Active'),
(709,  7, 'ENG', 'Cole',     'Palmer',      '2002-05-06', 20, NULL, 'FWD', NULL, 'Active'),
(710,  7, 'ENG', 'Morgan',   'Rogers',      '2002-07-26', 27, NULL, 'FWD', NULL, 'Active'),
(711,  7, 'ENG', 'Danny',    'Welbeck',     '1990-11-26', 18, NULL, 'FWD', NULL, 'Active');
