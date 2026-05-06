-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 02_data.sql
-- Description: Sample data — Seasons 2021 to 2024
-- ============================================================

USE ipl_analytics;

-- -----------------------------------------------
-- SEASONS
-- -----------------------------------------------
INSERT INTO seasons (season_year, start_date, end_date) VALUES
(2021, '2021-04-09', '2021-10-15'),
(2022, '2022-03-26', '2022-05-29'),
(2023, '2023-04-01', '2023-05-28'),
(2024, '2024-03-22', '2024-05-26');

-- -----------------------------------------------
-- VENUES
-- -----------------------------------------------
INSERT INTO venues (name, city, capacity) VALUES
('Wankhede Stadium',              'Mumbai',    33108),
('M. Chinnaswamy Stadium',        'Bangalore', 40000),
('Eden Gardens',                  'Kolkata',   68000),
('Narendra Modi Stadium',         'Ahmedabad', 132000),
('MA Chidambaram Stadium',        'Chennai',   50000),
('Rajiv Gandhi International',    'Hyderabad', 55000),
('Sawai Mansingh Stadium',        'Jaipur',    30000),
('Punjab Cricket Association',    'Mohali',    26950),
('Brabourne Stadium',             'Mumbai',    20000),
('DY Patil Sports Academy',       'Mumbai',    55000);

-- -----------------------------------------------
-- TEAMS
-- -----------------------------------------------
INSERT INTO teams (team_name, short_name, home_venue_id, owner, coach) VALUES
('Mumbai Indians',           'MI',  1,  'Reliance Industries',    'Mark Boucher'),
('Royal Challengers Bangalore','RCB',2, 'United Spirits Ltd',     'Andy Flower'),
('Kolkata Knight Riders',    'KKR', 3,  'Red Chillies Entertainment','Chandrakant Pandit'),
('Gujarat Titans',           'GT',  4,  'CVC Capital',            'Ashish Nehra'),
('Chennai Super Kings',      'CSK', 5,  'India Cements',          'Stephen Fleming'),
('Sunrisers Hyderabad',      'SRH', 6,  'Sun TV Network',         'Daniel Vettori'),
('Rajasthan Royals',         'RR',  7,  'Emerging Media',         'Kumar Sangakkara'),
('Punjab Kings',             'PBKS',8,  'KPSG Group',             'Trevor Bayliss'),
('Lucknow Super Giants',     'LSG', 9,  'RPSG Group',             'Justin Langer'),
('Delhi Capitals',           'DC',  10, 'GMR Group',              'Ricky Ponting');

-- Update season winners
UPDATE seasons SET winner_team_id = 5, runner_up_id  = 3 WHERE season_year = 2021; -- CSK won
UPDATE seasons SET winner_team_id = 4, runner_up_id  = 3 WHERE season_year = 2022; -- GT won
UPDATE seasons SET winner_team_id = 3, runner_up_id  = 4 WHERE season_year = 2023; -- KKR won
UPDATE seasons SET winner_team_id = 3, runner_up_id  = 5 WHERE season_year = 2024; -- KKR won

-- -----------------------------------------------
-- PLAYERS
-- -----------------------------------------------
INSERT INTO players (full_name, dob, nationality, batting_style, bowling_style, player_role, jersey_number) VALUES
-- Mumbai Indians
('Rohit Sharma',         '1987-04-30', 'Indian',      'Right-handed', 'Right-arm off-break',          'Batsman',         45),
('Jasprit Bumrah',       '1993-12-06', 'Indian',      'Right-handed', 'Right-arm fast',               'Bowler',          93),
('Suryakumar Yadav',     '1990-09-22', 'Indian',      'Right-handed', 'Right-arm off-break',          'Batsman',         63),
('Hardik Pandya',        '1993-10-11', 'Indian',      'Right-handed', 'Right-arm fast-medium',        'All-rounder',     228),
('Ishan Kishan',         '1998-07-18', 'Indian',      'Left-handed',  'None',                         'Wicket-keeper',   32),

-- Royal Challengers Bangalore
('Virat Kohli',          '1988-11-05', 'Indian',      'Right-handed', 'Right-arm medium',             'Batsman',         18),
('Glenn Maxwell',        '1988-10-14', 'Australian',  'Right-handed', 'Right-arm off-break',          'All-rounder',     32),
('Faf du Plessis',       '1984-07-13', 'South African','Right-handed','Right-arm medium',             'Batsman',         13),
('Mohammed Siraj',       '1994-03-13', 'Indian',      'Right-handed', 'Right-arm fast-medium',        'Bowler',          73),
('Dinesh Karthik',       '1985-06-01', 'Indian',      'Right-handed', 'None',                         'Wicket-keeper',   21),

-- Kolkata Knight Riders
('Shreyas Iyer',         '1994-12-06', 'Indian',      'Right-handed', 'Right-arm leg-break',          'Batsman',         41),
('Andre Russell',        '1988-04-29', 'West Indian', 'Right-handed', 'Right-arm fast-medium',        'All-rounder',     12),
('Sunil Narine',         '1988-05-26', 'West Indian', 'Left-handed',  'Right-arm off-break',          'All-rounder',     11),
('Nitish Rana',          '1994-12-27', 'Indian',      'Left-handed',  'Right-arm off-break',          'Batsman',         27),
('Varun Chakravarthy',   '1991-08-29', 'Indian',      'Right-handed', 'Right-arm mystery spin',       'Bowler',          29),

-- Gujarat Titans
('Hardik Pandya',        '1993-10-11', 'Indian',      'Right-handed', 'Right-arm fast-medium',        'All-rounder',     33), -- duplicate, different team
('Shubman Gill',         '1999-09-08', 'Indian',      'Right-handed', 'Right-arm off-break',          'Batsman',         77),
('Rashid Khan',          '1998-09-20', 'Afghan',      'Right-handed', 'Right-arm leg-break',          'All-rounder',     19),
('Mohammed Shami',       '1990-09-03', 'Indian',      'Right-handed', 'Right-arm fast-medium',        'Bowler',          11),
('David Miller',         '1989-06-10', 'South African','Left-handed', 'Right-arm medium',             'Batsman',         10),

-- Chennai Super Kings
('MS Dhoni',             '1981-07-07', 'Indian',      'Right-handed', 'Right-arm medium',             'Wicket-keeper',   7),
('Ruturaj Gaikwad',      '1997-01-31', 'Indian',      'Right-handed', 'Right-arm off-break',          'Batsman',         31),
('Ravindra Jadeja',      '1988-12-06', 'Indian',      'Left-handed',  'Left-arm slow orthodox',       'All-rounder',     8),
('Devon Conway',         '1991-07-08', 'New Zealand', 'Left-handed',  'None',                         'Wicket-keeper',   88),
('Deepak Chahar',        '1992-08-07', 'Indian',      'Right-handed', 'Right-arm medium-fast',        'Bowler',          90),

-- Sunrisers Hyderabad
('Pat Cummins',          '1993-05-08', 'Australian',  'Right-handed', 'Right-arm fast',               'All-rounder',     30),
('Travis Head',          '1993-12-29', 'Australian',  'Left-handed',  'Right-arm off-break',          'Batsman',         62),
('Heinrich Klaasen',     '1991-07-30', 'South African','Right-handed','None',                         'Wicket-keeper',   45),
('Bhuvneshwar Kumar',    '1990-02-05', 'Indian',      'Right-handed', 'Right-arm medium-fast',        'Bowler',          15),
('T Natarajan',          '1991-05-27', 'Indian',      'Left-handed',  'Left-arm fast-medium',         'Bowler',          91),

-- Rajasthan Royals
('Sanju Samson',         '1994-11-11', 'Indian',      'Right-handed', 'None',                         'Wicket-keeper',   9),
('Jos Buttler',          '1990-09-08', 'English',     'Right-handed', 'None',                         'Wicket-keeper',   7),
('Yuzvendra Chahal',     '1990-07-23', 'Indian',      'Right-handed', 'Right-arm leg-break',          'Bowler',          3),
('Trent Boult',          '1989-07-22', 'New Zealand', 'Left-handed',  'Left-arm fast-medium',         'Bowler',          18),
('Shimron Hetmyer',      '1996-12-26', 'West Indian', 'Left-handed',  'Right-arm off-break',          'Batsman',         55),

-- Punjab Kings
('Shikhar Dhawan',       '1985-12-05', 'Indian',      'Left-handed',  'Right-arm off-break',          'Batsman',         42),
('Liam Livingstone',     '1993-08-04', 'English',     'Right-handed', 'Right-arm leg-break',          'All-rounder',     23),
('Kagiso Rabada',        '1995-05-25', 'South African','Right-handed','Right-arm fast',               'Bowler',          25),
('Arshdeep Singh',       '2001-02-05', 'Indian',      'Left-handed',  'Left-arm fast-medium',         'Bowler',          2),
('Jonny Bairstow',       '1989-09-26', 'English',     'Right-handed', 'None',                         'Wicket-keeper',   51),

-- Lucknow Super Giants
('KL Rahul',             '1992-04-18', 'Indian',      'Right-handed', 'None',                         'Wicket-keeper',   1),
('Quinton de Kock',      '1992-12-17', 'South African','Left-handed', 'None',                         'Wicket-keeper',   2),
('Nicholas Pooran',      '1995-10-02', 'West Indian', 'Left-handed',  'None',                         'Wicket-keeper',   10),
('Mark Wood',            '1990-01-11', 'English',     'Right-handed', 'Right-arm fast',               'Bowler',          33),
('Ravi Bishnoi',         '2000-09-05', 'Indian',      'Right-handed', 'Right-arm leg-break',          'Bowler',          54),

-- Delhi Capitals
('David Warner',         '1986-10-27', 'Australian',  'Left-handed',  'Right-arm leg-break',          'Batsman',         31),
('Rishabh Pant',         '1997-10-04', 'Indian',      'Left-handed',  'None',                         'Wicket-keeper',   17),
('Axar Patel',           '1994-01-20', 'Indian',      'Left-handed',  'Left-arm slow orthodox',       'All-rounder',     20),
('Anrich Nortje',        '1993-11-16', 'South African','Right-handed','Right-arm fast',               'Bowler',          8),
('Kuldeep Yadav',        '1994-12-14', 'Indian',      'Left-handed',  'Left-arm wrist-spin',          'Bowler',          23);

-- Fix duplicate Hardik Pandya (remove the GT duplicate row, keep only the MI one)
DELETE FROM players WHERE full_name = 'Hardik Pandya' AND jersey_number = 33;

-- -----------------------------------------------
-- UMPIRES
-- -----------------------------------------------
INSERT INTO umpires (full_name, nationality) VALUES
('Anil Chaudhary',    'Indian'),
('Nitin Menon',       'Indian'),
('S Ravi',            'Indian'),
('Kumar Dharmasena',  'Sri Lankan'),
('Richard Illingworth','English'),
('Paul Reiffel',      'Australian'),
('Nandor Nagvenkar',  'Indian'),
('Virender Sharma',   'Indian');

-- -----------------------------------------------
-- PLAYER_TEAM (Season 2023 assignments)
-- -----------------------------------------------
INSERT INTO player_team (player_id, team_id, season_id, is_captain, is_wicketkeeper) VALUES
-- MI (team_id=1)
(1,  1, 3, 1, 0),  -- Rohit Sharma - captain
(2,  1, 3, 0, 0),  -- Bumrah
(3,  1, 3, 0, 0),  -- SKY
(4,  1, 3, 0, 0),  -- Hardik
(5,  1, 3, 0, 1),  -- Ishan Kishan - WK
-- RCB (team_id=2)
(6,  2, 3, 0, 0),  -- Kohli
(7,  2, 3, 0, 0),  -- Maxwell
(8,  2, 3, 1, 0),  -- Faf - captain
(9,  2, 3, 0, 0),  -- Siraj
(10, 2, 3, 0, 1),  -- DK - WK
-- KKR (team_id=3)
(11, 3, 3, 1, 0),  -- Shreyas - captain
(12, 3, 3, 0, 0),  -- Russell
(13, 3, 3, 0, 0),  -- Narine
(14, 3, 3, 0, 0),  -- Nitish
(15, 3, 3, 0, 0),  -- Varun
-- GT (team_id=4)
(17, 4, 3, 0, 0),  -- Gill (captain in 2023 after Hardik left)
(18, 4, 3, 0, 0),  -- Rashid
(19, 4, 3, 0, 0),  -- Shami
(20, 4, 3, 0, 0),  -- Miller
-- CSK (team_id=5)
(21, 5, 3, 0, 1),  -- Dhoni - WK
(22, 5, 3, 1, 0),  -- Ruturaj - captain
(23, 5, 3, 0, 0),  -- Jadeja
(24, 5, 3, 0, 0),  -- Conway
(25, 5, 3, 0, 0),  -- Deepak Chahar
-- SRH (team_id=6)
(26, 6, 3, 1, 0),  -- Cummins - captain
(27, 6, 3, 0, 0),  -- Travis Head
(28, 6, 3, 0, 1),  -- Klaasen - WK
(29, 6, 3, 0, 0),  -- Bhuvi
(30, 6, 3, 0, 0),  -- Natarajan
-- RR (team_id=7)
(31, 7, 3, 1, 1),  -- Samson - captain + WK
(32, 7, 3, 0, 0),  -- Buttler
(33, 7, 3, 0, 0),  -- Chahal
(34, 7, 3, 0, 0),  -- Boult
(35, 7, 3, 0, 0),  -- Hetmyer
-- PBKS (team_id=8)
(36, 8, 3, 1, 0),  -- Dhawan - captain
(37, 8, 3, 0, 0),  -- Livingstone
(38, 8, 3, 0, 0),  -- Rabada
(39, 8, 3, 0, 0),  -- Arshdeep
(40, 8, 3, 0, 1),  -- Bairstow - WK
-- LSG (team_id=9)
(41, 9, 3, 1, 1),  -- KL Rahul - captain + WK
(42, 9, 3, 0, 0),  -- Quinton
(43, 9, 3, 0, 0),  -- Pooran
(44, 9, 3, 0, 0),  -- Wood
(45, 9, 3, 0, 0),  -- Bishnoi
-- DC (team_id=10)
(46, 10, 3, 0, 0), -- Warner
(47, 10, 3, 0, 1), -- Pant - WK
(48, 10, 3, 1, 0), -- Axar - captain
(49, 10, 3, 0, 0), -- Nortje
(50, 10, 3, 0, 0); -- Kuldeep

-- -----------------------------------------------
-- AUCTIONS (2023 season)
-- -----------------------------------------------
INSERT INTO auctions (player_id, team_id, season_id, base_price, sold_price, auction_date) VALUES
(1,  1, 3, 1600.00, 1600.00, '2022-12-23'), -- Rohit retained
(6,  2, 3, 1500.00, 1500.00, '2022-12-23'), -- Kohli retained
(11, 3, 3,  800.00, 1256.75, '2023-02-13'), -- Shreyas Iyer
(17, 4, 3, 1600.00, 1600.00, '2022-12-23'), -- Shubman Gill retained
(21, 5, 3, 1200.00, 1200.00, '2022-12-23'), -- Dhoni retained
(22, 5, 3, 1600.00, 1600.00, '2022-12-23'), -- Ruturaj retained
(31, 7, 3, 1400.00, 1400.00, '2022-12-23'), -- Samson retained
(41, 9, 3, 1700.00, 1700.00, '2022-12-23'), -- KL Rahul retained
(26, 6, 3,  200.00, 2000.00, '2023-02-13'), -- Cummins big buy
(12, 3, 3,  200.00, 1200.00, '2023-02-13'), -- Russell
(7,  2, 3,  200.00,  999.00, '2023-02-13'), -- Maxwell
(18, 4, 3, 1500.00, 1500.00, '2022-12-23'); -- Rashid retained

-- -----------------------------------------------
-- MATCHES (2023 season - 10 sample matches)
-- -----------------------------------------------
INSERT INTO matches
    (season_id, venue_id, match_date, team1_id, team2_id, toss_winner_id, toss_decision,
     winner_team_id, win_margin, win_by, player_of_match_id, match_type)
VALUES
(3, 5,  '2023-04-02', 5, 10,  5, 'Bat',  5, 55, 'runs',    22, 'League'), -- CSK vs DC
(3, 2,  '2023-04-03', 2,  7,  7, 'Bowl', 2, 8,  'wickets', 8,  'League'), -- RCB vs RR
(3, 1,  '2023-04-04', 1,  9,  9, 'Bowl', 1, 5,  'wickets', 3,  'League'), -- MI vs LSG
(3, 3,  '2023-04-06', 3,  6,  3, 'Bat',  6, 23, 'runs',    26, 'League'), -- KKR vs SRH
(3, 4,  '2023-04-07', 4,  8,  4, 'Bat',  4, 62, 'runs',    19, 'League'), -- GT vs PBKS
(3, 7,  '2023-04-09', 7,  9,  7, 'Bowl', 7, 3,  'wickets', 32, 'League'), -- RR vs LSG
(3, 5,  '2023-04-10', 5,  2,  2, 'Bat',  5, 27, 'runs',    23, 'League'), -- CSK vs RCB
(3, 6,  '2023-04-12', 6,  1,  1, 'Bowl', 1, 6,  'wickets', 1,  'League'), -- SRH vs MI
(3, 8,  '2023-04-13', 8,  3,  3, 'Bowl', 3, 4,  'wickets', 12, 'League'), -- PBKS vs KKR
(3, 10, '2023-04-15', 10, 4,  4, 'Bowl', 4, 18, 'runs',    17, 'League'); -- DC vs GT

-- -----------------------------------------------
-- INNINGS (for first 3 matches)
-- -----------------------------------------------
INSERT INTO innings (match_id, batting_team_id, bowling_team_id, innings_number, total_runs, total_wickets, total_overs, extras) VALUES
(1, 5,  10, 1, 192, 3,  20.0, 12), -- CSK bat
(1, 10, 5,  2, 137, 10, 18.3, 8),  -- DC bat
(2, 7,  2,  1, 169, 6,  20.0, 10), -- RR bat
(2, 2,  7,  2, 172, 2,  18.1, 7),  -- RCB bat (won by 8 wkts)
(3, 9,  1,  1, 157, 7,  20.0, 9),  -- LSG bat
(3, 1,  9,  2, 160, 5,  19.2, 6);  -- MI bat (won by 5 wkts)

-- -----------------------------------------------
-- BALL BY BALL (Match 1 - CSK vs DC - sample overs)
-- -----------------------------------------------
INSERT INTO ball_by_ball (innings_id, over_number, ball_number, batsman_id, bowler_id, runs_scored, is_boundary, is_six) VALUES
(1, 1, 1, 22, 49, 4, 1, 0),
(1, 1, 2, 22, 49, 0, 0, 0),
(1, 1, 3, 24, 49, 1, 0, 0),
(1, 1, 4, 22, 49, 6, 0, 1),
(1, 1, 5, 22, 49, 0, 0, 0),
(1, 1, 6, 24, 49, 2, 0, 0),
(1, 2, 1, 22, 50, 0, 0, 0),
(1, 2, 2, 22, 50, 4, 1, 0),
(1, 2, 3, 24, 50, 6, 0, 1),
(1, 2, 4, 22, 50, 1, 0, 0),
(1, 2, 5, 24, 50, 0, 0, 0),
(1, 2, 6, 24, 50, 6, 0, 1),
(1, 19,1, 23, 49, 6, 0, 1),
(1, 19,2, 23, 49, 4, 1, 0),
(1, 19,3, 21, 49, 6, 0, 1),
(1, 19,4, 21, 49, 2, 0, 0),
(1, 19,5, 23, 49, 4, 1, 0),
(1, 19,6, 23, 49, 6, 0, 1),
(1, 20,1, 21, 50, 6, 0, 1),
(1, 20,2, 21, 50, 4, 1, 0),
(1, 20,3, 23, 50, 1, 0, 0),
(1, 20,4, 21, 50, 6, 0, 1),
(1, 20,5, 23, 50, 0, 0, 0),
(1, 20,6, 21, 50, 4, 1, 0);

-- DC innings wickets
INSERT INTO ball_by_ball (innings_id, over_number, ball_number, batsman_id, bowler_id, runs_scored, wicket_type, dismissed_player_id) VALUES
(2, 3, 3, 46, 25, 0, 'bowled',  46),
(2, 7, 2, 47, 23, 0, 'caught',  47),
(2, 9, 4, 48, 25, 0, 'lbw',     48),
(2,12, 1, 49, 23, 0, 'caught',  49),
(2,14, 3, 50, 22, 0, 'run out', 50);

-- -----------------------------------------------
-- TEAM STANDINGS (2023 season - partial)
-- -----------------------------------------------
INSERT INTO team_standings (team_id, season_id, matches_played, wins, losses, ties, no_result, points, nrr) VALUES
(5,  3, 14, 10, 4, 0, 0, 20,  0.652),
(4,  3, 14,  9, 5, 0, 0, 18,  0.443),
(1,  3, 14,  8, 6, 0, 0, 16,  0.192),
(3,  3, 14,  7, 7, 0, 0, 14,  0.087),
(2,  3, 14,  7, 7, 0, 0, 14, -0.063),
(9,  3, 14,  7, 7, 0, 0, 14, -0.110),
(6,  3, 14,  6, 8, 0, 0, 12, -0.212),
(7,  3, 14,  5, 9, 0, 0, 10, -0.222),
(10, 3, 14,  5, 9, 0, 0, 10, -0.335),
(8,  3, 14,  4,10, 0, 0,  8, -0.475);

-- -----------------------------------------------
-- INJURIES
-- -----------------------------------------------
INSERT INTO injuries (player_id, injury_type, injury_date, return_date, matches_missed) VALUES
(2,  'Side strain',           '2023-04-18', '2023-05-01', 3),
(47, 'Car accident recovery', '2022-12-30', '2024-04-01', 28),
(4,  'Ankle injury',          '2023-05-12', '2023-09-01', 5),
(26, 'Hamstring strain',      '2023-04-25', '2023-05-10', 2),
(34, 'Shoulder injury',       '2023-04-30', '2023-05-15', 3);

-- -----------------------------------------------
-- MATCH UMPIRES
-- -----------------------------------------------
INSERT INTO match_umpires (match_id, umpire_id, role) VALUES
(1, 1, 'On-field'), (1, 2, 'On-field'), (1, 3, 'Third Umpire'),
(2, 4, 'On-field'), (2, 5, 'On-field'), (2, 6, 'Third Umpire'),
(3, 7, 'On-field'), (3, 8, 'On-field'), (3, 1, 'Third Umpire'),
(4, 2, 'On-field'), (4, 3, 'On-field'), (4, 4, 'Third Umpire'),
(5, 5, 'On-field'), (5, 6, 'On-field'), (5, 7, 'Third Umpire');

SELECT 'Data inserted successfully!' AS status;
