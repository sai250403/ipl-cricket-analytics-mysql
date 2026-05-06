-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 08_indexes.sql
-- Description: Indexes for query performance optimization
-- ============================================================

USE ipl_analytics;

-- -----------------------------------------------
-- PLAYERS table indexes
-- -----------------------------------------------
CREATE INDEX idx_players_name       ON players(full_name);
CREATE INDEX idx_players_role       ON players(player_role);
CREATE INDEX idx_players_nationality ON players(nationality);

-- -----------------------------------------------
-- MATCHES table indexes
-- -----------------------------------------------
CREATE INDEX idx_matches_season     ON matches(season_id);
CREATE INDEX idx_matches_date       ON matches(match_date);
CREATE INDEX idx_matches_venue      ON matches(venue_id);
CREATE INDEX idx_matches_team1      ON matches(team1_id);
CREATE INDEX idx_matches_team2      ON matches(team2_id);
CREATE INDEX idx_matches_winner     ON matches(winner_team_id);

-- -----------------------------------------------
-- BALL_BY_BALL table indexes (most queried table)
-- -----------------------------------------------
CREATE INDEX idx_bbb_innings        ON ball_by_ball(innings_id);
CREATE INDEX idx_bbb_batsman        ON ball_by_ball(batsman_id);
CREATE INDEX idx_bbb_bowler         ON ball_by_ball(bowler_id);
CREATE INDEX idx_bbb_over           ON ball_by_ball(over_number);
CREATE INDEX idx_bbb_wicket         ON ball_by_ball(wicket_type);
CREATE INDEX idx_bbb_batsman_innings ON ball_by_ball(batsman_id, innings_id);

-- -----------------------------------------------
-- INNINGS table indexes
-- -----------------------------------------------
CREATE INDEX idx_innings_match      ON innings(match_id);
CREATE INDEX idx_innings_bat_team   ON innings(batting_team_id);

-- -----------------------------------------------
-- TEAM_STANDINGS indexes
-- -----------------------------------------------
CREATE INDEX idx_standings_season   ON team_standings(season_id);
CREATE INDEX idx_standings_points   ON team_standings(points DESC);

-- -----------------------------------------------
-- AUCTIONS indexes
-- -----------------------------------------------
CREATE INDEX idx_auctions_team      ON auctions(team_id, season_id);
CREATE INDEX idx_auctions_player    ON auctions(player_id);

-- -----------------------------------------------
-- DEMONSTRATE: EXPLAIN query before/after index usage
-- -----------------------------------------------

-- Check how MySQL uses indexes on a common query
EXPLAIN
SELECT p.full_name, SUM(b.runs_scored) AS total_runs
FROM ball_by_ball b
JOIN players p ON b.batsman_id = p.player_id
WHERE b.innings_id IN (SELECT innings_id FROM innings WHERE match_id = 1)
GROUP BY p.player_id
ORDER BY total_runs DESC;

SELECT 'Indexes created successfully!' AS status;
