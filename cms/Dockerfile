# syntax=docker/dockerfile:1

FROM node:24-bookworm-slim AS base
WORKDIR /app
# Next.js collects anonymous usage data by default.
ENV NEXT_TELEMETRY_DISABLED=1

# --- Dependencies (including dev) ---------------------------------------------------
FROM base AS deps
COPY package.json package-lock.json ./
RUN npm ci

# --- Development: source is bind-mounted, reloaded on save --------------------------
FROM deps AS dev
ENV NODE_ENV=development
COPY . .
EXPOSE 3001
CMD ["npx", "next", "dev", "--port", "3001", "--hostname", "0.0.0.0"]

# --- Build: production bundle with a self-contained server (output: standalone) ------
FROM deps AS build
COPY . .
RUN npm run build

# --- Runtime: the standalone server and static assets only, non-root ---------------
# Configuration (API_URL…) is read at run time from env_file, not baked into the image.
FROM base AS runtime
ENV NODE_ENV=production \
  PORT=3001 \
  HOSTNAME=0.0.0.0
COPY --from=build --chown=node:node /app/.next/standalone ./
COPY --from=build --chown=node:node /app/.next/static ./.next/static
COPY --from=build --chown=node:node /app/public ./public
USER node
EXPOSE 3001
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
  CMD ["node", "-e", "fetch('http://localhost:3001/login').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"]
CMD ["node", "server.js"]
