-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 04_procedures.sql
-- Description: Stored Procedures
-- ============================================================

USE ipl_analytics;

DELIMITER $$

-- -----------------------------------------------
-- PROCEDURE 1: Get Player Career Stats
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS sp_player_career_stats$$
CREATE PROCEDURE sp_player_career_stats(IN p_player_name VARCHAR(100))
BEGIN
    SELECT
        p.full_name,
        p.player_role,
        p.batting_style,
        p.bowling_style,
        COUNT(DISTINCT b.innings_id)      AS total_innings,
        SUM(b.runs_scored)                AS total_runs,
        MAX(b.runs_scored)                AS highest_score,
        ROUND(SUM(b.runs_scored) * 100.0 /
              NULLIF(COUNT(b.ball_id) - SUM(b.is_wide) - SUM(b.is_noball), 0), 2) AS strike_rate,
        SUM(b.is_boundary)                AS fours,
        SUM(b.is_six)                     AS sixes
    FROM players p
    LEFT JOIN ball_by_ball b ON p.player_id = b.batsman_id
    WHERE p.full_name LIKE CONCAT('%', p_player_name, '%')
    GROUP BY p.player_id;
END$$

-- -----------------------------------------------
-- PROCEDURE 2: Get Head-to-Head Record Between 2 Teams
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS sp_head_to_head$$
CREATE PROCEDURE sp_head_to_head(IN p_team1 VARCHAR(10), IN p_team2 VARCHAR(10))
BEGIN
    SELECT
        t1.short_name  AS team1,
        t2.short_name  AS team2,
        COUNT(m.match_id)                                        AS total_matches,
        SUM(CASE WHEN m.winner_team_id = t1.team_id THEN 1 ELSE 0 END) AS team1_wins,
        SUM(CASE WHEN m.winner_team_id = t2.team_id THEN 1 ELSE 0 END) AS team2_wins,
        SUM(CASE WHEN m.winner_team_id IS NULL      THEN 1 ELSE 0 END) AS no_result
    FROM matches m
    JOIN teams t1 ON m.team1_id = t1.team_id OR m.team2_id = t1.team_id
    JOIN teams t2 ON m.team1_id = t2.team_id OR m.team2_id = t2.team_id
    WHERE t1.short_name  = p_team1
      AND t2.short_name  = p_team2
      AND t1.team_id    <> t2.team_id
    GROUP BY t1.team_id, t2.team_id;
END$$

-- -----------------------------------------------
-- PROCEDURE 3: Get Match Summary by ID
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS sp_match_summary$$
CREATE PROCEDURE sp_match_summary(IN p_match_id INT)
BEGIN
    -- Match info
    SELECT * FROM vw_match_summary WHERE match_id = p_match_id;

    -- Innings summary
    SELECT
        t.team_name     AS batting_team,
        i.innings_number,
        i.total_runs,
        i.total_wickets,
        i.total_overs,
        i.extras
    FROM innings i
    JOIN teams t ON i.batting_team_id = t.team_id
    WHERE i.match_id = p_match_id
    ORDER BY i.innings_number;
END$$

-- -----------------------------------------------
-- PROCEDURE 4: Calculate Team Budget Remaining after Auction
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS sp_team_budget$$
CREATE PROCEDURE sp_team_budget(IN p_team_short_name VARCHAR(5), IN p_season_year YEAR)
BEGIN
    DECLARE v_total_budget DECIMAL(10,2) DEFAULT 9000.00; -- IPL budget in Lakhs

    SELECT
        t.team_name,
        s.season_year,
        v_total_budget                     AS total_budget_lakhs,
        COALESCE(SUM(a.sold_price), 0)     AS spent_lakhs,
        v_total_budget - COALESCE(SUM(a.sold_price), 0) AS remaining_lakhs,
        COUNT(a.auction_id)                AS players_bought
    FROM teams t
    JOIN seasons s ON s.season_year = p_season_year
    LEFT JOIN auctions a ON a.team_id = t.team_id AND a.season_id = s.season_id
    WHERE t.short_name = p_team_short_name
    GROUP BY t.team_id, s.season_id;
END$$

-- -----------------------------------------------
-- PROCEDURE 5: Top N Run Scorers in a Season
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS sp_top_run_scorers$$
CREATE PROCEDURE sp_top_run_scorers(IN p_season_year YEAR, IN p_top_n INT)
BEGIN
    SELECT
        p.full_name,
        t.short_name  AS team,
        SUM(b.runs_scored)  AS total_runs,
        SUM(b.is_boundary)  AS fours,
        SUM(b.is_six)       AS sixes,
        ROUND(SUM(b.runs_scored) * 100.0 /
              NULLIF(COUNT(b.ball_id) - SUM(b.is_wide), 0), 2) AS strike_rate
    FROM ball_by_ball b
    JOIN players p      ON b.batsman_id  = p.player_id
    JOIN innings i      ON b.innings_id  = i.innings_id
    JOIN matches m      ON i.match_id    = m.match_id
    JOIN seasons s      ON m.season_id   = s.season_id
    JOIN player_team pt ON p.player_id   = pt.player_id AND pt.season_id = m.season_id
    JOIN teams t        ON pt.team_id    = t.team_id
    WHERE s.season_year = p_season_year
    GROUP BY p.player_id, t.team_id
    ORDER BY total_runs DESC
    LIMIT p_top_n;
END$$

DELIMITER ;

SELECT 'Stored procedures created successfully!' AS status;
