-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 01_schema.sql
-- Description: All table definitions with constraints
-- ============================================================

CREATE DATABASE IF NOT EXISTS ipl_analytics;
USE ipl_analytics;

-- -----------------------------------------------
-- 1. SEASONS
-- -----------------------------------------------
CREATE TABLE seasons (
    season_id     INT AUTO_INCREMENT PRIMARY KEY,
    season_year   YEAR NOT NULL UNIQUE,
    start_date    DATE NOT NULL,
    end_date      DATE NOT NULL,
    winner_team_id INT,
    runner_up_id   INT
);

-- -----------------------------------------------
-- 2. VENUES
-- -----------------------------------------------
CREATE TABLE venues (
    venue_id   INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    city       VARCHAR(50)  NOT NULL,
    capacity   INT          NOT NULL,
    CONSTRAINT chk_capacity CHECK (capacity > 0)
);

-- -----------------------------------------------
-- 3. TEAMS
-- -----------------------------------------------
CREATE TABLE teams (
    team_id        INT AUTO_INCREMENT PRIMARY KEY,
    team_name      VARCHAR(100) NOT NULL UNIQUE,
    short_name     VARCHAR(5)   NOT NULL UNIQUE,
    home_venue_id  INT,
    owner          VARCHAR(100),
    coach          VARCHAR(100),
    FOREIGN KEY (home_venue_id) REFERENCES venues(venue_id)
);

-- -----------------------------------------------
-- 4. PLAYERS
-- -----------------------------------------------
CREATE TABLE players (
    player_id      INT AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    dob            DATE,
    nationality    VARCHAR(50)  NOT NULL DEFAULT 'Indian',
    batting_style  ENUM('Right-handed','Left-handed') DEFAULT 'Right-handed',
    bowling_style  VARCHAR(50)  DEFAULT 'None',
    player_role    ENUM('Batsman','Bowler','All-rounder','Wicket-keeper') NOT NULL,
    jersey_number  INT,
    CONSTRAINT chk_jersey CHECK (jersey_number BETWEEN 1 AND 99)
);

-- -----------------------------------------------
-- 5. PLAYER_TEAM (which player played for which team per season)
-- -----------------------------------------------
CREATE TABLE player_team (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    player_id       INT NOT NULL,
    team_id         INT NOT NULL,
    season_id       INT NOT NULL,
    is_captain      TINYINT(1) DEFAULT 0,
    is_wicketkeeper TINYINT(1) DEFAULT 0,
    FOREIGN KEY (player_id)  REFERENCES players(player_id),
    FOREIGN KEY (team_id)    REFERENCES teams(team_id),
    FOREIGN KEY (season_id)  REFERENCES seasons(season_id),
    UNIQUE KEY uq_player_season (player_id, season_id)
);

-- -----------------------------------------------
-- 6. AUCTIONS
-- -----------------------------------------------
CREATE TABLE auctions (
    auction_id   INT AUTO_INCREMENT PRIMARY KEY,
    player_id    INT            NOT NULL,
    team_id      INT            NOT NULL,
    season_id    INT            NOT NULL,
    base_price   DECIMAL(10,2)  NOT NULL,
    sold_price   DECIMAL(10,2)  NOT NULL,
    auction_date DATE           NOT NULL,
    FOREIGN KEY (player_id)  REFERENCES players(player_id),
    FOREIGN KEY (team_id)    REFERENCES teams(team_id),
    FOREIGN KEY (season_id)  REFERENCES seasons(season_id),
    CONSTRAINT chk_sold_price CHECK (sold_price >= base_price)
);

-- -----------------------------------------------
-- 7. UMPIRES
-- -----------------------------------------------
CREATE TABLE umpires (
    umpire_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    nationality VARCHAR(50)  NOT NULL
);

-- -----------------------------------------------
-- 8. MATCHES
-- -----------------------------------------------
CREATE TABLE matches (
    match_id           INT AUTO_INCREMENT PRIMARY KEY,
    season_id          INT         NOT NULL,
    venue_id           INT         NOT NULL,
    match_date         DATE        NOT NULL,
    team1_id           INT         NOT NULL,
    team2_id           INT         NOT NULL,
    toss_winner_id     INT         NOT NULL,
    toss_decision      ENUM('Bat','Bowl') NOT NULL,
    winner_team_id     INT,
    win_margin         INT,
    win_by             ENUM('runs','wickets'),
    player_of_match_id INT,
    match_type         ENUM('League','Qualifier 1','Eliminator','Qualifier 2','Final') DEFAULT 'League',
    FOREIGN KEY (season_id)          REFERENCES seasons(season_id),
    FOREIGN KEY (venue_id)           REFERENCES venues(venue_id),
    FOREIGN KEY (team1_id)           REFERENCES teams(team_id),
    FOREIGN KEY (team2_id)           REFERENCES teams(team_id),
    FOREIGN KEY (toss_winner_id)     REFERENCES teams(team_id),
    FOREIGN KEY (winner_team_id)     REFERENCES teams(team_id),
    FOREIGN KEY (player_of_match_id) REFERENCES players(player_id)
);

-- -----------------------------------------------
-- 9. MATCH_UMPIRES
-- -----------------------------------------------
CREATE TABLE match_umpires (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    match_id   INT NOT NULL,
    umpire_id  INT NOT NULL,
    role       ENUM('On-field','Third Umpire','Fourth Umpire') NOT NULL,
    FOREIGN KEY (match_id)  REFERENCES matches(match_id),
    FOREIGN KEY (umpire_id) REFERENCES umpires(umpire_id)
);

-- -----------------------------------------------
-- 10. INNINGS
-- -----------------------------------------------
CREATE TABLE innings (
    innings_id       INT AUTO_INCREMENT PRIMARY KEY,
    match_id         INT           NOT NULL,
    batting_team_id  INT           NOT NULL,
    bowling_team_id  INT           NOT NULL,
    innings_number   TINYINT       NOT NULL,
    total_runs       INT           DEFAULT 0,
    total_wickets    INT           DEFAULT 0,
    total_overs      DECIMAL(4,1)  DEFAULT 0.0,
    extras           INT           DEFAULT 0,
    FOREIGN KEY (match_id)        REFERENCES matches(match_id),
    FOREIGN KEY (batting_team_id) REFERENCES teams(team_id),
    FOREIGN KEY (bowling_team_id) REFERENCES teams(team_id),
    CONSTRAINT chk_wickets CHECK (total_wickets BETWEEN 0 AND 10),
    CONSTRAINT chk_innings_num CHECK (innings_number IN (1,2))
);

-- -----------------------------------------------
-- 11. BALL_BY_BALL
-- -----------------------------------------------
CREATE TABLE ball_by_ball (
    ball_id             INT AUTO_INCREMENT PRIMARY KEY,
    innings_id          INT         NOT NULL,
    over_number         INT         NOT NULL,
    ball_number         INT         NOT NULL,
    batsman_id          INT         NOT NULL,
    bowler_id           INT         NOT NULL,
    runs_scored         INT         DEFAULT 0,
    extras              INT         DEFAULT 0,
    wicket_type         ENUM('bowled','caught','lbw','run out','stumped','hit wicket','retired') DEFAULT NULL,
    dismissed_player_id INT         DEFAULT NULL,
    is_wide             TINYINT(1)  DEFAULT 0,
    is_noball           TINYINT(1)  DEFAULT 0,
    is_boundary         TINYINT(1)  DEFAULT 0,
    is_six              TINYINT(1)  DEFAULT 0,
    FOREIGN KEY (innings_id)          REFERENCES innings(innings_id),
    FOREIGN KEY (batsman_id)          REFERENCES players(player_id),
    FOREIGN KEY (bowler_id)           REFERENCES players(player_id),
    FOREIGN KEY (dismissed_player_id) REFERENCES players(player_id),
    CONSTRAINT chk_over   CHECK (over_number  BETWEEN 1 AND 20),
    CONSTRAINT chk_ball   CHECK (ball_number  BETWEEN 1 AND 10)
);

-- -----------------------------------------------
-- 12. INJURIES
-- -----------------------------------------------
CREATE TABLE injuries (
    injury_id      INT AUTO_INCREMENT PRIMARY KEY,
    player_id      INT         NOT NULL,
    injury_type    VARCHAR(100) NOT NULL,
    injury_date    DATE        NOT NULL,
    return_date    DATE,
    matches_missed INT         DEFAULT 0,
    FOREIGN KEY (player_id) REFERENCES players(player_id)
);

-- -----------------------------------------------
-- 13. TEAM_STANDINGS
-- -----------------------------------------------
CREATE TABLE team_standings (
    standing_id     INT AUTO_INCREMENT PRIMARY KEY,
    team_id         INT           NOT NULL,
    season_id       INT           NOT NULL,
    matches_played  INT           DEFAULT 0,
    wins            INT           DEFAULT 0,
    losses          INT           DEFAULT 0,
    ties            INT           DEFAULT 0,
    no_result       INT           DEFAULT 0,
    points          INT           DEFAULT 0,
    nrr             DECIMAL(5,3)  DEFAULT 0.000,
    FOREIGN KEY (team_id)  REFERENCES teams(team_id),
    FOREIGN KEY (season_id) REFERENCES seasons(season_id),
    UNIQUE KEY uq_team_season (team_id, season_id)
);

-- -----------------------------------------------
-- 14. AUDIT LOG (for tracking changes)
-- -----------------------------------------------
CREATE TABLE audit_log (
    log_id       INT AUTO_INCREMENT PRIMARY KEY,
    table_name   VARCHAR(50)   NOT NULL,
    action       ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    record_id    INT           NOT NULL,
    changed_at   DATETIME      DEFAULT CURRENT_TIMESTAMP,
    description  VARCHAR(255)
);

SELECT 'Schema created successfully!' AS status;
