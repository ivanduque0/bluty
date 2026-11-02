# Bluty CMS

Web administration panel for Bluty: buildings, units, gates, members, schedules, restrictions and devices. Built with **Next.js 16** (App Router, Cache Components), **React 19**, **Tailwind CSS 4** and **shadcn/ui**, in Spanish and English.

## Sections

| Section    | Path         | What it does                                                                                                                                                                                                                                                                                                                                                          |
| ---------- | ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Contracts  | `/contracts` | Buildings: details, member limits per unit, gates and contract-level restrictions                                                                                                                                                                                                                                                                                     |
| Units      | `/units`     | A contract's units; each unit's page has its members (add by phone, role, weekly schedule, suspend, remove, restrictions, app phone) and unit-level restrictions                                                                                                                                                                                                      |
| Access log | `/events`    | Every opening attempt of a contract, filtered by result, direction (entry or exit), gate, unit, dates and person (name or phone)                                                                                                                                                                                                                                      |
| App users  | `/app-users` | People who use the app, one row per membership, by name or phone and by contract; lists nothing until one of them is given                                                                                                                                                                                                                                            |
| Devices    | `/devices`   | Wi-Fi networks (with a password view behind yours), controllers and actuators anchored to one, links within a network, one-time secrets and keys, each controller's status, firmware and Wi-Fi signal from its heartbeats, and each device's provisioning data (with your password; for an online controller, the command with its MQTT flags). **Super admins only** |
| CMS users  | `/cms-users` | Admin accounts. Everyone sees them; super admins create, delete and set passwords                                                                                                                                                                                                                                                                                     |
| My account | `/account`   | Your details and your password                                                                                                                                                                                                                                                                                                                                        |

Staff and super admins use the same panel; what only super admins can do is hidden for staff and also refused by the API.

## How it talks to the API

The browser never calls the API and never sees a token. The Next.js server sits in between (Backend for Frontend):

```
Browser ──► Next.js server (this app) ──► Bluty API
            - tokens in httpOnly cookies
            - renews the session in the proxy
```

- **Login / logout** are Server Actions that call `/cms/auth/*` and keep the access and refresh tokens in `httpOnly` cookies.
- **Session renewal:** the access cookie expires with its token (15 minutes). The [proxy](src/proxy.ts) renews it with the refresh token before rendering, since pages can't write cookies; Server Actions renew it themselves ([action-api](src/lib/api/action-api.ts)). If two requests renew at once, the one that loses the race keeps the cookies and reloads the page with those the winner set, instead of logging the user out.
- **Typed API client:** `src/lib/api/schema.d.ts` is generated from the backend's `openapi.json` (`npm run api:types`), and `openapi-fetch` checks every call against it. A breaking API change fails `npm run typecheck`.
- **Cache Components:** page shells (sidebar, headers) prerender and show instantly; anything that reads the session streams in behind `<Suspense>`.
- **Browser IP:** every call reaches the API from this server, so for login limits it tells the API which browser is calling ([client-ip](src/lib/api/client-ip.ts)), proven with `CMS_PROXY_SECRET`.

## Languages

English (default, `/contracts`) and Spanish (`/es/contracts`) with [next-intl](https://next-intl.dev). A browser set to Spanish is sent to the Spanish pages on its first visit. Texts are in [`messages/`](messages).

## Running it

Create `cms/.env` from the example once. `API_URL` points to where the API runs, as seen from the CMS: host `api` when the CMS runs in Docker, `localhost` when it runs on your machine.

```bash
cp .env.example .env
```

| Variable                | Description                                                                                                                                                                                                                 | Default                 |
| ----------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------- |
| `API_URL`               | Where this server reaches the API                                                                                                                                                                                           | `http://localhost:3000` |
| `SESSION_COOKIE_SECURE` | Session cookies are `Secure` in production builds; `false` only to try that image over plain http                                                                                                                           | production: `true`      |
| `CMS_PROXY_SECRET`      | Same value as in `backend/.env`. Lets the API trust the browser IP this server forwards, so login limits count per person instead of per CMS server                                                                         | —                       |
| `TRUSTED_PROXY_HOPS`    | Proxies in front of the CMS that append the browser's IP to `X-Forwarded-For` (browsers can send that header too, so only their entries are trusted). `0`: nothing in front, no IP forwarded. Behind one load balancer: `1` | `0`                     |

**With Docker** (from the repository root), together with the whole stack: PostgreSQL, the migrate job, the MQTT broker, Redis and the API. The broker needs its certificates first (`docker/mosquitto/certs.sh init`, see [docker/mosquitto/README.md](../docker/mosquitto/README.md)); the full setup is in [Getting started](../README.md#getting-started):

```bash
docker compose up -d --build                                # compiled, non-root image
docker compose -f docker-compose.local.yaml up --build      # from the source, reload on save
```

**On your machine** (Node.js 24), with the API running and `API_URL=http://localhost:3000`:

```bash
npm install
npm run dev            # http://localhost:3001
```

The CMS is at **http://localhost:3001** in every mode.

| Script                            |                                                               |
| --------------------------------- | ------------------------------------------------------------- |
| `npm run dev`                     | Development server on port 3001 (the API uses 3000)           |
| `npm run build`                   | Production build (`output: standalone`, for the Docker image) |
| `npm start`                       | Serves that build on port 3001 (after `npm run build`)        |
| `npm run typecheck`               | Generates Next.js route types, then `tsc`                     |
| `npm run lint`                    | ESLint                                                        |
| `npm run format` / `format:check` | Format / check formatting with Prettier (CI runs the check)   |
| `npm test`                        | Unit tests (Vitest)                                           |
| `npm run test:e2e`                | End-to-end tests (Playwright; builds and starts API and CMS)  |
| `npm run api:types`               | Regenerates the API types from `../backend/openapi.json`      |

## Tests

Unit tests with [Vitest](https://vitest.dev) and Testing Library, next to the code they test (`*.spec.ts(x)`): Server Actions against a fake API ([`src/test/fake-api.ts`](src/test/fake-api.ts)), components in Spanish ([`src/test/render.tsx`](src/test/render.tsx)), and the logic kept apart from the UI (schedules, time zones, restrictions, passwords). The pre-push hook and CI run them with the build.

```bash
npm test               # once
npx vitest             # watch mode
```

**End-to-end** tests with [Playwright](https://playwright.dev) in [`e2e/`](e2e): a few critical paths (login, a contract with a gate and a restriction, a unit member with a schedule, a controller linked to an actuator with its one-time secrets, searching people and the access log, changing a password, renewing an expired session and ending a revoked one) in Chromium, against the real API and database. Playwright builds and starts both on their own ports (API 3100, CMS 3101), after emptying the `bluty_test` database and creating a super admin ([`e2e/start-api.sh`](e2e/start-api.sh)). Data for each test is prepared through the API ([`e2e/api.ts`](e2e/api.ts)); the browser only goes through what the test is about. PostgreSQL must be running.

```bash
npx playwright install chromium   # once
npm run test:e2e
```

## Structure

```
src/
├── app/[locale]/
│   ├── login/              # login page and form
│   └── (panel)/            # everything behind the session: sidebar layout + sections
│       ├── contracts/      # list, detail with gates and restrictions
│       ├── units/          # list per contract; [contractId]/[unitId]: members, schedules
│       ├── events/         # access log
│       ├── app-users/      # app users (one row per membership), app phone dialog
│       ├── devices/        # Wi-Fi networks, controllers, actuators, links (super admins)
│       ├── cms-users/      # CMS accounts and their passwords
│       └── account/        # my account: change password
├── app/api/session/end/    # clears a session the API rejected (pages can't delete cookies)
├── components/
│   ├── ui/                 # shadcn/ui components
│   ├── layout/             # sidebar, user menu, language and theme switchers
│   ├── page/               # page header, tables' shared parts, dialogs, searchable select
│   └── restrictions/       # the restrictions card, shared by contract, unit and member
├── hooks/                  # debounced search
├── i18n/                   # locales, routing, request config
├── lib/
│   ├── api/                # typed API clients (pages and Server Actions), browser IP, errors
│   ├── auth/               # login and logout Server Actions, current user
│   ├── session/            # session cookies and renewal
│   ├── restrictions/       # restriction rows and actions for the three levels
│   └── *.ts                # schedules, time zones, passwords, text search
├── test/                   # test helpers (fake API, render with translations)
└── proxy.ts                # session renewal, login redirects, locale routing
```
