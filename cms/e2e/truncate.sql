-- Empties every table but the migrations history, like the backend e2e tests do
-- (test/utils/test-app.ts). Run only against bluty_test, from start-api.sh.
DO $$
DECLARE
  tables text;
BEGIN
  SELECT string_agg(format('%I', tablename), ', ')
    INTO tables
    FROM pg_tables
    WHERE schemaname = 'public' AND tablename <> '_prisma_migrations';
  IF tables IS NOT NULL THEN
    EXECUTE 'TRUNCATE ' || tables || ' RESTART IDENTITY CASCADE';
  END IF;
END $$;
