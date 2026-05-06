-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 07_advanced_queries.sql
-- Description: Window functions, CTEs, Subqueries, complex JOINs
-- ============================================================

USE ipl_analytics;

-- ============================================================
-- SECTION 1: WINDOW FUNCTIONS
-- ============================================================

-- Query 1: RANK — Top batsmen by total runs in 2023
SELECT
    full_name,
    team,
    total_runs,
    RANK()         OVER (ORDER BY total_runs DESC) AS `rank`,
    DENSE_RANK()   OVER (ORDER BY total_runs DESC) AS `dense_rank`,
    ROW_NUMBER()   OVER (ORDER BY total_runs DESC) AS `row_num`
FROM vw_batsman_stats
WHERE season_year = 2023
ORDER BY total_runs DESC;


-- Query 2: PARTITION BY — Rank players within each team by runs
SELECT
    full_name,
    team,
    total_runs,
    RANK() OVER (PARTITION BY team ORDER BY total_runs DESC) AS rank_in_team
FROM vw_batsman_stats
WHERE season_year = 2023
ORDER BY team, rank_in_team;


-- Query 3: LAG/LEAD — Compare each team's NRR with the team above and below
SELECT
    team_name,
    season_year,
    points,
    nrr,
    LAG(nrr)  OVER (PARTITION BY season_year ORDER BY points DESC) AS prev_team_nrr,
    LEAD(nrr) OVER (PARTITION BY season_year ORDER BY points DESC) AS next_team_nrr
FROM vw_points_table pt
JOIN teams t ON pt.short_name = t.short_name
ORDER BY season_year, points DESC;


-- Query 4: NTILE — Divide teams into performance quartiles
SELECT
    team_name,
    points,
    nrr,
    NTILE(4) OVER (ORDER BY points DESC, nrr DESC) AS quartile
FROM vw_points_table
WHERE season_year = 2023;


-- Query 5: Running total of sixes hit over-by-over (Match 1)
SELECT
    over_number,
    SUM(is_six)                                AS sixes_this_over,
    SUM(SUM(is_six)) OVER (ORDER BY over_number ROWS UNBOUNDED PRECEDING) AS running_total_sixes
FROM ball_by_ball b
JOIN innings i ON b.innings_id = i.innings_id
WHERE i.match_id = 1 AND i.innings_number = 1
GROUP BY over_number
ORDER BY over_number;


-- ============================================================
-- SECTION 2: CTEs (Common Table Expressions)
-- ============================================================

-- Query 6: CTE — Teams that qualified for playoffs (top 4)
WITH PlayoffTeams AS (
    SELECT team_name, short_name, points, nrr, season_year,
           RANK() OVER (PARTITION BY season_year ORDER BY points DESC, nrr DESC) AS position
    FROM vw_points_table
)
SELECT team_name, short_name, points, nrr, season_year, position
FROM PlayoffTeams
WHERE position <= 4
ORDER BY season_year, position;


-- Query 7: Recursive CTE — Generate over numbers 1 to 20
WITH RECURSIVE over_list AS (
    SELECT 1 AS over_num
    UNION ALL
    SELECT over_num + 1 FROM over_list WHERE over_num < 20
)
SELECT over_num FROM over_list;


-- Query 8: Multi-step CTE — Find players who scored above team average
WITH PlayerRuns AS (
    SELECT
        p.full_name,
        t.short_name AS team,
        SUM(b.runs_scored) AS runs
    FROM ball_by_ball b
    JOIN players p ON b.batsman_id = p.player_id
    JOIN innings i ON b.innings_id = i.innings_id
    JOIN matches m ON i.match_id = m.match_id
    JOIN player_team pt ON p.player_id = pt.player_id AND pt.season_id = m.season_id
    JOIN teams t ON pt.team_id = t.team_id
    WHERE m.season_id = 3
    GROUP BY p.player_id, t.team_id
),
TeamAvgRuns AS (
    SELECT team, ROUND(AVG(runs), 2) AS avg_runs
    FROM PlayerRuns
    GROUP BY team
)
SELECT pr.full_name, pr.team, pr.runs, ta.avg_runs,
       ROUND(pr.runs - ta.avg_runs, 2) AS above_average_by
FROM PlayerRuns pr
JOIN TeamAvgRuns ta ON pr.team = ta.team
WHERE pr.runs > ta.avg_runs
ORDER BY above_average_by DESC;


-- ============================================================
-- SECTION 3: SUBQUERIES
-- ============================================================

-- Query 9: Players who have been Player of the Match more than once
SELECT p.full_name, t.short_name, COUNT(*) AS potm_count
FROM matches m
JOIN players p ON m.player_of_match_id = p.player_id
JOIN player_team pt ON p.player_id = pt.player_id AND pt.season_id = m.season_id
JOIN teams t ON pt.team_id = t.team_id
WHERE m.player_of_match_id IN (
    SELECT player_of_match_id
    FROM matches
    WHERE player_of_match_id IS NOT NULL
    GROUP BY player_of_match_id
    HAVING COUNT(*) > 1
)
GROUP BY p.player_id, t.team_id
ORDER BY potm_count DESC;


-- Query 10: Matches where the winning team batted second (chased successfully)
SELECT ms.*
FROM vw_match_summary ms
WHERE ms.win_by = 'wickets'; -- Won batting 2nd


-- Query 11: Venues that hosted more than 1 match
SELECT v.name, v.city, COUNT(m.match_id) AS matches_hosted
FROM venues v
JOIN matches m ON v.venue_id = m.venue_id
GROUP BY v.venue_id
HAVING COUNT(m.match_id) > 1
ORDER BY matches_hosted DESC;


-- ============================================================
-- SECTION 4: COMPLEX JOINS
-- ============================================================

-- Query 12: Full player profile — player details + current team + auction price + injuries
SELECT
    p.full_name,
    p.player_role,
    p.nationality,
    p.batting_style,
    t.team_name,
    s.season_year,
    a.sold_price       AS auction_price_lakhs,
    CASE WHEN i.injury_id IS NOT NULL THEN 'Injured' ELSE 'Fit' END AS fitness_status,
    i.injury_type,
    i.matches_missed
FROM players p
JOIN player_team pt ON p.player_id = pt.player_id
JOIN teams      t  ON pt.team_id   = t.team_id
JOIN seasons    s  ON pt.season_id = s.season_id
LEFT JOIN auctions a ON p.player_id = a.player_id AND a.season_id = pt.season_id
LEFT JOIN injuries i ON p.player_id = i.player_id
WHERE s.season_year = 2023
ORDER BY t.team_name, p.full_name;


-- Query 13: Toss advantage analysis — Does winning toss help win the match?
SELECT
    toss_decision,
    COUNT(*) AS total_matches,
    SUM(CASE WHEN toss_winner_id = winner_team_id THEN 1 ELSE 0 END) AS toss_winner_won,
    ROUND(
        SUM(CASE WHEN toss_winner_id = winner_team_id THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS win_percentage_after_toss
FROM matches
GROUP BY toss_decision;


-- Query 14: Bowlers with best economy in powerplay (overs 1-6)
SELECT
    p.full_name          AS bowler,
    t.short_name         AS team,
    COUNT(b.ball_id)     AS balls_bowled,
    SUM(b.runs_scored + b.extras)  AS runs_given,
    COUNT(b.wicket_type) AS wickets,
    ROUND(SUM(b.runs_scored + b.extras) * 6.0 /
          NULLIF(COUNT(b.ball_id), 0), 2) AS powerplay_economy
FROM ball_by_ball b
JOIN innings i      ON b.innings_id  = i.innings_id
JOIN matches m      ON i.match_id    = m.match_id
JOIN players p      ON b.bowler_id   = p.player_id
JOIN player_team pt ON p.player_id   = pt.player_id AND pt.season_id = m.season_id
JOIN teams t        ON pt.team_id    = t.team_id
WHERE b.over_number BETWEEN 1 AND 6
GROUP BY p.player_id, t.team_id
HAVING balls_bowled >= 6
ORDER BY powerplay_economy ASC;


-- ============================================================
-- SECTION 5: AGGREGATE & GROUP BY
-- ============================================================

-- Query 15: Season summary stats
SELECT
    s.season_year,
    COUNT(DISTINCT m.match_id)        AS total_matches,
    SUM(i.total_runs)                 AS total_runs_scored,
    ROUND(AVG(i.total_runs), 1)       AS avg_runs_per_innings,
    SUM(b.is_six)                     AS total_sixes,
    SUM(b.is_boundary)                AS total_fours,
    COUNT(b.wicket_type)              AS total_wickets
FROM seasons s
JOIN matches       m ON s.season_id   = m.season_id
JOIN innings       i ON m.match_id    = i.match_id
JOIN ball_by_ball  b ON i.innings_id  = b.innings_id
WHERE s.season_year = 2023
GROUP BY s.season_id;

SELECT 'Advanced queries executed successfully!' AS status;
