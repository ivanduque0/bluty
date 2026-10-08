# Bluty — Backend API

NestJS + TypeScript API for Bluty. Architecture and decisions: [../docs/architecture.md](../docs/architecture.md).

## Requirements

- Node.js 24+
- Docker (for PostgreSQL)

## Setup

```bash
# from the repository root: start PostgreSQL (also creates the bluty_test database)
docker compose up -d postgres

# from backend/
cp .env.example .env   # then set CMS_JWT_SECRET to a random value (see the comment in the file)
npm install            # also generates the Prisma client
npm run db:migrate     # applies migrations to the development database
npm run start:dev
```

Health check: `GET http://localhost:3000/health`

### First CMS user

The CMS has no sign-up: create the first super admin from the command line. A random password is printed once.

```bash
npm run cms:create-super-admin -- --email you@example.com --name "Your Name"
```

### End-to-end tests

E2E tests run against a separate `bluty_test` database configured in [`.env.test`](.env.test). They truncate every table before each case, so the setup refuses to run against any database whose name doesn't end in `_test`. Migrations are applied automatically before the suite.

If your PostgreSQL volume existed before the test database was added, create it once:

```bash
docker exec bluty-postgres createdb -U bluty bluty_test
```

## Scripts

| Script | Description |
|---|---|
| `npm run start:dev` | Start the API in watch mode |
| `npm test` | Unit tests (Vitest) |
| `npm run test:e2e` | End-to-end tests against `bluty_test` |
| `npm run test:cov` | Unit tests with coverage |
| `npm run lint` | Lint with oxlint |
| `npm run typecheck` | TypeScript type check (`tsc --noEmit`) |
| `npm run format` / `format:check` | Format / check formatting with Prettier |
| `npm run build` | Compile to `dist/` |
| `npm run cms:create-super-admin` | Create a CMS super admin |
| `npm run prisma:generate` | Regenerate the Prisma client after editing the schema |
| `npm run db:migrate` | Create and apply a migration (`prisma migrate dev`) |
| `npm run db:studio` | Browse the database with Prisma Studio |

## Environment variables

Validated at startup ([`src/shared/config/env.validation.ts`](src/shared/config/env.validation.ts)): the API refuses to start if one is missing or invalid.

| Variable | Description | Default |
|---|---|---|
| `DATABASE_URL` | PostgreSQL connection string | — |
| `PORT` | HTTP port | `3000` |
| `CMS_JWT_SECRET` | Secret for CMS access tokens (32+ chars) | — |
| `CMS_ACCESS_TOKEN_TTL_SECONDS` | CMS access token lifetime | `900` |
| `CMS_REFRESH_TOKEN_TTL_DAYS` | CMS refresh token lifetime | `30` |

## API

### CMS authentication and users

| Method | Path | Auth | Description |
|---|---|---|---|
| `POST` | `/cms/auth/login` | — | Email + password → access token (JWT) + refresh token. Rate-limited |
| `POST` | `/cms/auth/refresh` | — | Rotates the refresh token. Reusing a rotated token revokes all sessions. Rate-limited |
| `POST` | `/cms/auth/logout` | — | Revokes a refresh token |
| `GET` | `/cms/auth/me` | CMS | Current CMS user |
| `GET` | `/cms/users` | CMS | List CMS users |
| `POST` | `/cms/users` | `super_admin` | Create a CMS user (audited) |
| `DELETE` | `/cms/users/:id` | `super_admin` | Soft-delete a CMS user and revoke its sessions (audited) |

## Structure

Feature modules at the top (screaming architecture), hexagonal layers inside each one ([ADR-0008](../docs/adr/0008-feature-modules-with-hexagonal-architecture.md)).

```
src/
├── cms-auth/                # CMS login, refresh token rotation, logout, guards, roles
│   ├── domain/                  # refresh token rules, roles, errors
│   ├── application/
│   │   ├── ports/               # CmsAccountRepository, RefreshTokenRepository, PasswordHasher, AccessTokenIssuer…
│   │   ├── use-cases/           # Login, RefreshSession, Logout, GetCurrentAccount
│   │   └── testing/             # in-memory adapters for unit tests
│   ├── infrastructure/          # Prisma repositories, Argon2, JWT
│   ├── http/                    # controller, DTOs, guards, error filter
│   └── cms-auth.module.ts
├── cms-users/               # CMS user accounts (same layout); depends on cms-auth
│   └── cli/                     # create-super-admin command
├── access/
│   └── domain/              # access decision: evaluateAccess(), schedules
├── health/                  # GET /health
├── shared/                  # cross-feature kernel
│   ├── domain/                  # DomainError, email normalisation
│   ├── application/ports/       # Clock, AuditTrail
│   ├── infrastructure/          # PrismaService, SystemClock, PrismaAuditTrail
│   ├── config/                  # environment validation
│   └── http/                    # base error filter (domain error → HTTP status)
└── generated/prisma/        # generated Prisma client (git-ignored)
prisma/
├── schema/                  # data model, split by domain (Prisma multi-file schema)
└── migrations/              # SQL migrations (includes hand-written CHECK constraints and partial indexes)
test/
├── setup/global-setup.ts    # safety check (_test database) + migrations
├── utils/test-app.ts        # app factory, database reset, seed helpers
└── *.e2e-spec.ts
```

### Tests

| Level | Where | Database |
|---|---|---|
| Domain rules | `*/domain/*.spec.ts` | No |
| Use cases | `*/application/use-cases/*.spec.ts`, with in-memory adapters | No |
| Adapters | `*/infrastructure/*.spec.ts` | No |
| Full HTTP flows | `test/*.e2e-spec.ts` | `bluty_test` |
