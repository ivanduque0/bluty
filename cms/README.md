# Bluty CMS

Web administration panel for Bluty: buildings, units, gates, members, schedules, restrictions and devices. Built with **Next.js 16** (App Router, Cache Components), **React 19**, **Tailwind CSS 4** and **shadcn/ui**, in Spanish and English.

## How it talks to the API

The browser never calls the API and never sees a token. The Next.js server sits in between (Backend for Frontend):

```
Browser ──► Next.js server (this app) ──► Bluty API
            - tokens in httpOnly cookies
            - renews the session in the proxy
```

- **Login / logout** are Server Actions that call `/cms/auth/*` and keep the access and refresh tokens in `httpOnly` cookies.
- **Session renewal:** the access cookie expires with its token (15 minutes). The [proxy](src/proxy.ts) renews it with the refresh token before rendering, since pages can't write cookies; Server Actions renew it themselves ([action-api](src/lib/api/action-api.ts)).
- **Typed API client:** `src/lib/api/schema.d.ts` is generated from the backend's `openapi.json` (`npm run api:types`), and `openapi-fetch` checks every call against it. A breaking API change fails `npm run typecheck`.
- **Cache Components:** page shells (sidebar, headers) prerender and show instantly; anything that reads the session streams in behind `<Suspense>`.

## Languages

Spanish (default, `/contracts`) and English (`/en/contracts`) with [next-intl](https://next-intl.dev). Texts are in [`messages/`](messages).

## Running it

Create `cms/.env` from the example once. `API_URL` points to where the API runs, as seen from the CMS: host `api` when the CMS runs in Docker, `localhost` when it runs on your machine.

```bash
cp .env.example .env
```

**With Docker** (from the repository root), together with PostgreSQL and the API:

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

| Script              |                                                               |
| ------------------- | ------------------------------------------------------------- |
| `npm run dev`       | Development server on port 3001 (the API uses 3000)           |
| `npm run build`     | Production build (`output: standalone`, for the Docker image) |
| `npm run typecheck` | Generates Next.js route types, then `tsc`                     |
| `npm run lint`      | ESLint                                                        |
| `npm test`          | Unit tests (Vitest)                                           |
| `npm run api:types` | Regenerates the API types from `../backend/openapi.json`      |

## Structure

```
src/
├── app/[locale]/
│   ├── login/              # login page and form
│   └── (panel)/            # everything behind the session: sidebar layout + pages
├── app/api/session/end/    # clears a session the API rejected (pages can't delete cookies)
├── components/
│   ├── ui/                 # shadcn/ui components
│   ├── layout/             # sidebar, user menu, language switcher
│   └── page/               # page header, skeletons
├── i18n/                   # locales, routing, request config
├── lib/
│   ├── api/                # typed API clients (pages and Server Actions), errors
│   ├── auth/               # login and logout Server Actions
│   └── session/            # session cookies and renewal
└── proxy.ts                # session renewal, login redirects, locale routing
```
