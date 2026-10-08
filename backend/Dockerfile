# syntax=docker/dockerfile:1

# Debian slim (glibc): argon2 ships prebuilt native binaries for it.
FROM node:24-bookworm-slim AS base
WORKDIR /app

# --- Dependencies (including dev) and generated Prisma client -------------------
# OpenSSL: the Prisma CLI's schema engine (migrate, generate) detects and links it;
# the slim base image doesn't include it. The runtime image doesn't need it: the app
# talks to PostgreSQL through the pg driver adapter.
FROM base AS deps
RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl \
  && rm -rf /var/lib/apt/lists/*
COPY package.json package-lock.json prisma.config.ts ./
COPY prisma ./prisma
RUN npm ci

# --- Development: source is bind-mounted, compiled and reloaded on save ---------
FROM deps AS dev
ENV NODE_ENV=development
# procps provides `ps`: `nest start --watch` uses it to find and kill the running app
# before restarting. Without it the old process survives, keeping ports 3000 and 9229
# busy (EADDRINUSE on every reload). The slim base image doesn't include it.
RUN apt-get update \
  && apt-get install -y --no-install-recommends procps \
  && rm -rf /var/lib/apt/lists/*
COPY . .
EXPOSE 3000 9229
CMD ["npx", "nest", "start", "--debug", "0.0.0.0:9229", "--watch"]

# --- Migrations: one-off job (needs the Prisma CLI, a dev dependency) -----------
FROM deps AS migrate
CMD ["npx", "prisma", "migrate", "deploy"]

# --- Build: compile TypeScript ---------------------------------------------------
FROM deps AS build
COPY . .
RUN npm run build

# --- Production dependencies: clean install of what the compiled app needs -------
# The prisma CLI and typescript are optional peers of @prisma/client and
# @nestjs/swagger, so npm marks them "devOptional": they are only dropped when both
# dev and optional dependencies are omitted. The only purely optional package is
# pg-cloudflare (Cloudflare Workers), which Node doesn't use. Scripts are skipped:
# the Prisma client is already compiled into dist/, and argon2 ships prebuilt binaries.
FROM base AS prod-deps
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --omit=optional --ignore-scripts

# --- Runtime: compiled code and production dependencies only, non-root ---------
FROM base AS runtime
ENV NODE_ENV=production
COPY --from=build --chown=node:node /app/package.json ./
COPY --from=prod-deps --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
  CMD ["node", "-e", "fetch('http://localhost:3000/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"]
CMD ["node", "dist/main.js"]
