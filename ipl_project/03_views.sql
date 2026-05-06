-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 03_views.sql
-- Description: All views for reporting and analysis
-- ============================================================

USE ipl_analytics;

-- -----------------------------------------------
-- VIEW 1: Team Points Table (like real IPL standings)
-- -----------------------------------------------
CREATE OR REPLACE VIEW vw_points_table AS
SELECT
    t.team_name,
    t.short_name,
    ts.matches_played,
    ts.wins,
    ts.losses,
    ts.points,
    ts.nrr,
    s.season_year,
    RANK() OVER (PARTITION BY ts.season_id ORDER BY ts.points DESC, ts.nrr DESC) AS position
FROM team_standings ts
JOIN teams   t ON ts.team_id   = t.team_id
JOIN seasons s ON ts.season_id = s.season_id;

-- -----------------------------------------------
-- VIEW 2: Player Match Stats (runs per match)
-- -----------------------------------------------
CREATE OR REPLACE VIEW vw_batsman_stats AS
SELECT
    p.full_name,
    t.short_name AS team,
    s.season_year,
    COUNT(DISTINCT b.innings_id)                        AS innings_played,
    SUM(b.runs_scored)                                  AS total_runs,
    MAX(b.runs_scored)                                  AS highest_score,
    ROUND(SUM(b.runs_scored) / NULLIF(COUNT(DISTINCT b.innings_id), 0), 2) AS average,
    SUM(b.is_boundary)                                  AS fours,
    SUM(b.is_six)                                       AS sixes,
    ROUND(SUM(b.runs_scored) * 100.0 /
          NULLIF(COUNT(b.ball_id) - SUM(b.is_wide) - SUM(b.is_noball), 0), 2) AS strike_rate
FROM ball_by_ball b
JOIN players      p  ON b.batsman_id  = p.player_id
JOIN innings      i  ON b.innings_id  = i.innings_id
JOIN matches      m  ON i.match_id    = m.match_id
JOIN seasons      s  ON m.season_id   = s.season_id
JOIN player_team  pt ON p.player_id   = pt.player_id AND pt.season_id = m.season_id
JOIN teams        t  ON pt.team_id    = t.team_id
GROUP BY p.player_id, t.short_name, s.season_year;

-- -----------------------------------------------
-- VIEW 3: Bowler Stats
-- -----------------------------------------------
CREATE OR REPLACE VIEW vw_bowler_stats AS
SELECT
    p.full_name,
    t.short_name AS team,
    s.season_year,
    COUNT(DISTINCT b.innings_id)    AS innings_bowled,
    FLOOR(COUNT(b.ball_id) / 6)    AS overs_bowled,
    SUM(b.runs_scored + b.extras)  AS runs_conceded,
    COUNT(b.wicket_type)           AS wickets,
    ROUND(SUM(b.runs_scored + b.extras) * 6.0 /
          NULLIF(COUNT(b.ball_id), 0), 2) AS economy_rate,
    ROUND(COUNT(b.ball_id) * 1.0  /
          NULLIF(COUNT(b.wicket_type), 0), 2) AS bowling_average
FROM ball_by_ball b
JOIN players      p  ON b.bowler_id   = p.player_id
JOIN innings      i  ON b.innings_id  = i.innings_id
JOIN matches      m  ON i.match_id    = m.match_id
JOIN seasons      s  ON m.season_id   = s.season_id
JOIN player_team  pt ON p.player_id   = pt.player_id AND pt.season_id = m.season_id
JOIN teams        t  ON pt.team_id    = t.team_id
GROUP BY p.player_id, t.short_name, s.season_year;

-- -----------------------------------------------
-- VIEW 4: Orange Cap (top run scorer per season)
-- -----------------------------------------------
CREATE OR REPLACE VIEW vw_orange_cap AS
SELECT season_year, full_name, team, total_runs, strike_rate
FROM (
    SELECT *,
           RANK() OVER (PARTITION BY season_year ORDER BY total_runs DESC) AS rnk
    FROM vw_batsman_stats
) ranked
WHERE rnk = 1;

-- -----------------------------------------------
-- VIEW 5: Purple Cap (top wicket taker per season)
-- -----------------------------------------------
CREATE OR REPLACE VIEW vw_purple_cap AS
SELECT season_year, full_name, team, wickets, economy_rate
FROM (
    SELECT *,
           RANK() OVER (PARTITION BY season_year ORDER BY wickets DESC) AS rnk
    FROM vw_bowler_stats
) ranked
WHERE rnk = 1;

-- -----------------------------------------------
-- VIEW 6: Match Summary View
-- -----------------------------------------------
CREATE OR REPLACE VIEW vw_match_summary AS
SELECT
    m.match_id,
    s.season_year,
    v.name           AS venue,
    v.city,
    m.match_date,
    t1.team_name     AS team1,
    t2.team_name     AS team2,
    tw.team_name     AS toss_winner,
    m.toss_decision,
    wt.team_name     AS winner,
    m.win_margin,
    m.win_by,
    p.full_name      AS player_of_match,
    m.match_type
FROM matches m
JOIN seasons s  ON m.season_id          = s.season_id
JOIN venues  v  ON m.venue_id           = v.venue_id
JOIN teams   t1 ON m.team1_id           = t1.team_id
JOIN teams   t2 ON m.team2_id           = t2.team_id
JOIN teams   tw ON m.toss_winner_id     = tw.team_id
LEFT JOIN teams t  ON m.winner_team_id  = t.team_id
LEFT JOIN teams wt ON m.winner_team_id  = wt.team_id
LEFT JOIN players p ON m.player_of_match_id = p.player_id;

-- -----------------------------------------------
-- VIEW 7: Auction ROI View (price paid vs performance)
-- -----------------------------------------------
CREATE OR REPLACE VIEW vw_auction_roi AS
SELECT
    p.full_name,
    t.team_name,
    s.season_year,
    a.base_price,
    a.sold_price,
    ROUND(a.sold_price / a.base_price, 2) AS price_multiplier,
    bs.total_runs,
    bs.strike_rate
FROM auctions a
JOIN players  p  ON a.player_id  = p.player_id
JOIN teams    t  ON a.team_id    = t.team_id
JOIN seasons  s  ON a.season_id  = s.season_id
LEFT JOIN vw_batsman_stats bs
    ON p.full_name = bs.full_name AND s.season_year = bs.season_year;

SELECT 'Views created successfully!' AS status;
