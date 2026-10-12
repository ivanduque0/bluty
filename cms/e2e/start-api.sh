#!/bin/sh
# Starts the API for the CMS end-to-end tests (see playwright.config.ts) on a clean
# bluty_test database: the same one the backend e2e tests use, never the dev database.
set -e
cd "$(dirname "$0")/../../backend"

# Secrets and DATABASE_URL for tests only.
set -a
. ./.env.test
set +a
case "$DATABASE_URL" in
  *_test\?* | *_test) ;;
  *)
    echo "Refusing to reset a database whose name doesn't end in _test: $DATABASE_URL" >&2
    exit 1
    ;;
esac

# Pending migrations, then every table emptied: the same as the backend e2e tests.
npx prisma migrate deploy
npx prisma db execute --file ../cms/e2e/truncate.sql
npm run build
node dist/cms-users/cli/create-super-admin.js \
  --email "$E2E_ADMIN_EMAIL" --name "E2E Admin" --password "$E2E_ADMIN_PASSWORD"
PORT="$E2E_API_PORT" exec node dist/main
