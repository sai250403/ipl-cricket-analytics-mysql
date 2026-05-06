-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 05_triggers.sql
-- Description: All triggers for automatic data management
-- ============================================================

USE ipl_analytics;

DELIMITER $$

-- -----------------------------------------------
-- TRIGGER 1: After match result inserted/updated
--            → Auto-update team standings (wins/losses/points)
-- -----------------------------------------------
DROP TRIGGER IF EXISTS trg_after_match_insert$$
CREATE TRIGGER trg_after_match_insert
AFTER INSERT ON matches
FOR EACH ROW
BEGIN
    -- Update winner's record
    IF NEW.winner_team_id IS NOT NULL THEN
        INSERT INTO team_standings (team_id, season_id, matches_played, wins, losses, points)
        VALUES (NEW.winner_team_id, NEW.season_id, 1, 1, 0, 2)
        ON DUPLICATE KEY UPDATE
            matches_played = matches_played + 1,
            wins           = wins + 1,
            points         = points + 2;

        -- Determine loser
        IF NEW.winner_team_id = NEW.team1_id THEN
            INSERT INTO team_standings (team_id, season_id, matches_played, wins, losses, points)
            VALUES (NEW.team2_id, NEW.season_id, 1, 0, 1, 0)
            ON DUPLICATE KEY UPDATE
                matches_played = matches_played + 1,
                losses         = losses + 1;
        ELSE
            INSERT INTO team_standings (team_id, season_id, matches_played, wins, losses, points)
            VALUES (NEW.team1_id, NEW.season_id, 1, 0, 1, 0)
            ON DUPLICATE KEY UPDATE
                matches_played = matches_played + 1,
                losses         = losses + 1;
        END IF;
    END IF;

    -- Log the action
    INSERT INTO audit_log (table_name, action, record_id, description)
    VALUES ('matches', 'INSERT', NEW.match_id,
            CONCAT('Match added: match_id=', NEW.match_id, ' season_id=', NEW.season_id));
END$$

-- -----------------------------------------------
-- TRIGGER 2: Before auction insert
--            → Validate team hasn't exceeded budget (9000 Lakhs)
-- -----------------------------------------------
DROP TRIGGER IF EXISTS trg_before_auction_insert$$
CREATE TRIGGER trg_before_auction_insert
BEFORE INSERT ON auctions
FOR EACH ROW
BEGIN
    DECLARE v_spent DECIMAL(10,2) DEFAULT 0;
    DECLARE v_budget DECIMAL(10,2) DEFAULT 9000.00;

    SELECT COALESCE(SUM(sold_price), 0)
    INTO v_spent
    FROM auctions
    WHERE team_id = NEW.team_id AND season_id = NEW.season_id;

    IF (v_spent + NEW.sold_price) > v_budget THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: Team has exceeded the IPL auction budget of 9000 Lakhs!';
    END IF;
END$$

-- -----------------------------------------------
-- TRIGGER 3: After auction insert
--            → Log auction activity
-- -----------------------------------------------
DROP TRIGGER IF EXISTS trg_after_auction_insert$$
CREATE TRIGGER trg_after_auction_insert
AFTER INSERT ON auctions
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, description)
    VALUES ('auctions', 'INSERT', NEW.auction_id,
            CONCAT('Player ID ', NEW.player_id, ' sold to team ID ',
                   NEW.team_id, ' for ', NEW.sold_price, ' Lakhs'));
END$$

-- -----------------------------------------------
-- TRIGGER 4: After injury insert
--            → Log injury event
-- -----------------------------------------------
DROP TRIGGER IF EXISTS trg_after_injury_insert$$
CREATE TRIGGER trg_after_injury_insert
AFTER INSERT ON injuries
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id, description)
    VALUES ('injuries', 'INSERT', NEW.injury_id,
            CONCAT('Player ID ', NEW.player_id, ' injured: ', NEW.injury_type,
                   ' on ', NEW.injury_date));
END$$

-- -----------------------------------------------
-- TRIGGER 5: Before player_team insert
--            → Prevent same player in 2 teams same season
-- -----------------------------------------------
DROP TRIGGER IF EXISTS trg_before_player_team_insert$$
CREATE TRIGGER trg_before_player_team_insert
BEFORE INSERT ON player_team
FOR EACH ROW
BEGIN
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_count
    FROM player_team
    WHERE player_id = NEW.player_id
      AND season_id = NEW.season_id
      AND team_id  <> NEW.team_id;

    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERROR: Player is already assigned to another team this season!';
    END IF;
END$$

DELIMITER ;

SELECT 'Triggers created successfully!' AS status;
