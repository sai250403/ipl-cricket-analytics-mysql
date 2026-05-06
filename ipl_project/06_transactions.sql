-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: 06_transactions.sql
-- Description: Transaction examples showing ACID properties
-- ============================================================

USE ipl_analytics;

-- ============================================================
-- TRANSACTION 1: IPL Auction — Buy a player
-- Both actions succeed together OR both rollback
-- (deduct budget tracking + assign player to team)
-- ============================================================

START TRANSACTION;

-- Step 1: Record auction sale
INSERT INTO auctions (player_id, team_id, season_id, base_price, sold_price, auction_date)
VALUES (33, 5, 3, 100.00, 650.00, '2023-02-13'); -- Yuzvendra Chahal to CSK (hypothetical)

-- Step 2: Assign player to team for that season
INSERT INTO player_team (player_id, team_id, season_id, is_captain, is_wicketkeeper)
VALUES (33, 5, 3, 0, 0)
ON DUPLICATE KEY UPDATE team_id = 5;

-- Step 3: Log in audit
INSERT INTO audit_log (table_name, action, record_id, description)
VALUES ('auctions', 'INSERT', LAST_INSERT_ID(),
        'TRANSACTION: Auction purchase confirmed for player_id=33, team CSK');

COMMIT;

SELECT 'Transaction 1 (Auction Buy) committed successfully!' AS status;


-- ============================================================
-- TRANSACTION 2: Match Result Update
-- Update match winner + both team standings atomically
-- ============================================================

START TRANSACTION;

-- Update match winner (match 5 result was already set, this shows update pattern)
UPDATE matches
SET winner_team_id = 4, win_margin = 62, win_by = 'runs'
WHERE match_id = 5;

-- Update winner standings
UPDATE team_standings
SET wins = wins + 0, points = points + 0  -- already correct from trigger, just showing pattern
WHERE team_id = 4 AND season_id = 3;

-- Log it
INSERT INTO audit_log (table_name, action, record_id, description)
VALUES ('matches', 'UPDATE', 5, 'TRANSACTION: Match 5 result finalized - GT won by 62 runs');

COMMIT;

SELECT 'Transaction 2 (Match Result Update) committed successfully!' AS status;


-- ============================================================
-- TRANSACTION 3: Rollback Demo — Attempt to overspend budget
-- ============================================================

START TRANSACTION;

-- This will cause an error because the trigger checks budget
-- Wrapped in a savepoint to show rollback
SAVEPOINT before_invalid_buy;

-- Attempt to insert an auction that violates budget (very high amount)
-- Trigger trg_before_auction_insert will fire and raise an error
-- In a real app, your application code would ROLLBACK on error

-- We simulate the check manually here:
SELECT
    CASE
        WHEN (SELECT COALESCE(SUM(sold_price),0) FROM auctions WHERE team_id=1 AND season_id=3) + 99999 > 9000
        THEN 'BUDGET EXCEEDED — rolling back'
        ELSE 'Budget OK — proceeding'
    END AS budget_check;

ROLLBACK TO SAVEPOINT before_invalid_buy;
ROLLBACK;

SELECT 'Transaction 3 (Rollback demo) completed!' AS status;


-- ============================================================
-- TRANSACTION 4: Player Trade between teams mid-season
-- ============================================================

START TRANSACTION;

-- Remove player from old team
UPDATE player_team
SET team_id = 3  -- KKR
WHERE player_id = 14 AND season_id = 3; -- Nitish Rana moves to KKR (already there, demo)

-- Log the trade
INSERT INTO audit_log (table_name, action, record_id, description)
VALUES ('player_team', 'UPDATE', 14,
        'TRANSACTION: Player trade — Nitish Rana reassigned within season 3');

COMMIT;

SELECT 'Transaction 4 (Player Trade) committed successfully!' AS status;
