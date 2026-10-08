#!/bin/sh
# Runs only when the PostgreSQL volume is created for the first time.
# Creates "<POSTGRES_DB>_test", used by the backend e2e tests (they truncate it before each case).
set -e
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -c "CREATE DATABASE \"${POSTGRES_DB}_test\" OWNER \"$POSTGRES_USER\";"
