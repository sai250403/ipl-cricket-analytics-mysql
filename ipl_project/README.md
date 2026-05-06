# 🏏 IPL Cricket Analytics & Team Management System
### A Complete MySQL Project for Portfolio / Interview

---

## 📌 Project Overview
A full-featured database system that manages IPL teams, players, matches, auctions, and performance analytics. Covers every major SQL concept used in real enterprise databases.

---

## 🗂️ File Structure

| File | Description |
|------|-------------|
| `01_schema.sql` | All 14 tables with PKs, FKs, constraints |
| `02_data.sql` | Real IPL data — teams, players, matches (2021–2024) |
| `03_views.sql` | 7 views — Orange Cap, Purple Cap, Points Table, etc. |
| `04_procedures.sql` | 5 stored procedures — stats, head-to-head, budget |
| `05_triggers.sql` | 5 triggers — standings update, budget check, audit log |
| `06_transactions.sql` | 4 transactions — auction buy, match result, rollback demo |
| `07_advanced_queries.sql` | 15 queries — Window functions, CTEs, subqueries, JOINs |
| `08_indexes.sql` | Performance indexes + EXPLAIN demo |
| `run_all.sql` | Master file — runs everything in correct order |

---

## ⚙️ How to Run

### Option 1: Run master file (recommended)
```bash
mysql -u root -p < run_all.sql
```

### Option 2: Run file by file in VSCode MySQL extension
Open each `.sql` file in order (01 → 08) and execute.

### Option 3: MySQL Workbench
File → Open SQL Script → run in order 01 to 08.

---

## ✅ SQL Concepts Covered

| Concept | Where Used |
|---------|-----------|
| DDL — CREATE, ALTER | `01_schema.sql` |
| DML — INSERT, UPDATE, DELETE | `02_data.sql`, `06_transactions.sql` |
| Complex JOINs (5-table) | `07_advanced_queries.sql` Query 12 |
| Views | `03_views.sql` |
| Stored Procedures | `04_procedures.sql` |
| Triggers | `05_triggers.sql` |
| Transactions + Rollback | `06_transactions.sql` |
| Window Functions (RANK, DENSE_RANK, LAG, LEAD, NTILE) | `07_advanced_queries.sql` |
| CTEs (including Recursive) | `07_advanced_queries.sql` |
| Subqueries | `07_advanced_queries.sql` |
| Indexes + EXPLAIN | `08_indexes.sql` |
| Aggregate Functions | Throughout |
| ENUM, CHECK, UNIQUE Constraints | `01_schema.sql` |
| ON DUPLICATE KEY UPDATE | `05_triggers.sql` |
| SIGNAL (error handling in trigger) | `05_triggers.sql` |

---

## 📊 Database Tables

```
seasons → teams → matches → innings → ball_by_ball
                ↓               ↓
            players         umpires
                ↓
           player_team
                ↓
            auctions
                ↓
            injuries
                ↓
        team_standings
                ↓
           audit_log
```

---

## 🔧 Prerequisites
- MySQL 8.0+ (uses Window Functions which require MySQL 8+)
- MySQL Workbench or VSCode with MySQL extension

---

## 🎯 Key Queries to Show in Interview

```sql
-- 1. Points table with rankings
SELECT * FROM vw_points_table WHERE season_year = 2023;

-- 2. Orange Cap holder
SELECT * FROM vw_orange_cap;

-- 3. Head-to-head between two teams
CALL sp_head_to_head('CSK', 'MI');

-- 4. Top 5 run scorers in 2023
CALL sp_top_run_scorers(2023, 5);

-- 5. Full player profile with team, auction price, injury status
-- (Query 12 in 07_advanced_queries.sql)
```

---

## 👤 Author
Built as a portfolio project demonstrating MySQL skills for a DBA role.
