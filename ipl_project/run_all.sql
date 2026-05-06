-- ============================================================
-- IPL Cricket Analytics & Team Management System
-- File: run_all.sql
-- Description: Master file — runs all scripts in correct order
-- Run this ONE file to set up the entire project
-- ============================================================

-- Run in order:
SOURCE 01_schema.sql;
SOURCE 02_data.sql;
SOURCE 03_views.sql;
SOURCE 04_procedures.sql;
SOURCE 05_triggers.sql;
SOURCE 06_transactions.sql;
SOURCE 08_indexes.sql;
SOURCE 07_advanced_queries.sql;

SELECT '==========================================' AS '';
SELECT ' IPL Analytics DB setup COMPLETE!        ' AS '';
SELECT '==========================================' AS '';
