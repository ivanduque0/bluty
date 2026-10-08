-- Runs only when the PostgreSQL volume is created for the first time.
-- The e2e tests use this separate database and truncate it before each case.
CREATE DATABASE bluty_test OWNER bluty;
