#!/bin/sh
# Builds and starts the CMS for its end-to-end tests, against the API of start-api.sh.
set -e
cd "$(dirname "$0")/.."
npm run build
# The standalone server serves static files only from its own folder.
cp -r .next/static .next/standalone/.next/
cp -r public .next/standalone/
API_URL="http://localhost:$E2E_API_PORT" PORT="$E2E_CMS_PORT" \
  exec node .next/standalone/server.js
