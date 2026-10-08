# Bluty — Backend API

NestJS + TypeScript API for Bluty. Architecture and decisions: [../docs/architecture.md](../docs/architecture.md).

## Requirements

- Node.js 24+
- Docker (for PostgreSQL)

## Setup

```bash
# from the repository root: start PostgreSQL
docker compose up -d postgres

# from backend/
cp .env.example .env
npm install          # also generates the Prisma client
npm run db:migrate   # creates/applies migrations in the local database
npm run start:dev
```

Health check: `GET http://localhost:3000/health`

## Scripts

| Script | Description |
|---|---|
| `npm run start:dev` | Start the API in watch mode |
| `npm test` | Unit tests (Vitest) |
| `npm run test:e2e` | End-to-end tests |
| `npm run test:cov` | Unit tests with coverage |
| `npm run lint` | Lint with oxlint |
| `npm run build` | Compile to `dist/` |
| `npm run prisma:generate` | Regenerate the Prisma client after editing the schema |
| `npm run db:migrate` | Create and apply a migration (`prisma migrate dev`) |
| `npm run db:studio` | Browse the database with Prisma Studio |

## Structure

```
src/
├── access/
│   └── domain/          # Pure access rules (no framework, no database)
│       ├── access-policy.ts   # evaluateAccess(): membership + gate + time → decision
│       └── schedule.ts        # Weekly schedule rules and time-zone handling
├── health/              # GET /health
├── prisma/              # PrismaService (PostgreSQL via driver adapter)
└── generated/prisma/    # Generated Prisma client (git-ignored)
prisma/
├── schema/              # Data model, split by domain (Prisma multi-file schema)
│   ├── schema.prisma        # generator + datasource
│   ├── contract.prisma      # Contract, Unit, Gate
│   ├── membership.prisma    # User, UserDevice, Membership, ScheduleRule
│   ├── restriction.prisma   # GateRestriction, ServiceRestriction
│   ├── device.prisma        # Controller, Actuator, ControllerActuator
│   ├── access-event.prisma  # AccessEvent
│   └── cms.prisma           # CmsUser, AuditLog
└── migrations/          # SQL migrations (includes hand-written CHECK constraints and partial indexes)
```

The access rules live in a framework-free `domain/` folder on purpose: they are the core of the system, are unit-tested in isolation, and will be mirrored in the Flutter app, which applies the same rules for BLE opens (see ADR-0004).
