# ADR-0008: Feature modules with hexagonal architecture inside

- **Status:** Accepted
- **Date:** 2026-10-08

## Context

The backend will grow to many features: CMS authentication, CMS users, contracts and units, memberships and schedules, restrictions, devices, access events, app authentication. We need one structure that:

- shows **what the system does** at a glance (screaming architecture),
- keeps business rules independent of NestJS, Prisma and other libraries,
- lets use cases be unit-tested quickly, without a database,
- is applied the same way everywhere, so every module reads alike.

Options considered:

| Option | Pros | Cons |
|---|---|---|
| Layers at the top (`controllers/`, `services/`, `repositories/`) | Familiar | Says nothing about the domain; a feature is spread across folders |
| Standard NestJS modules (controller → service → Prisma) | Little boilerplate | Business rules mix with persistence; services are hard to test without a database |
| Hexagonal for the core only, NestJS layers elsewhere | Effort where rules are | Two styles in one codebase; every new module starts with "which style?" |
| Vertical slices (one folder per use case) | Everything for a use case together | Many tiny controllers; shared domain and ports end up grouped by layer anyway; uncommon in NestJS |
| **Feature modules, hexagonal inside each** | Top level screams the domain; one consistent internal template; maps 1:1 to NestJS modules | More files per feature (ports, adapters, mappers) |

## Decision

**Top level: one folder per feature**, each one a NestJS module:

```
src/
├── cms-auth/       # CMS login, sessions, guards, roles
├── cms-users/      # CMS user accounts
├── access/         # access decision rules
├── health/         # liveness endpoint
├── …               # contracts, memberships, devices, …
└── shared/         # cross-feature kernel: Clock, AuditTrail, DomainError, email, config,
                    # PrismaService, HTTP error filter base
```

Technical pieces (configuration, Prisma client, base filters) live in `shared/`, and feature-specific tooling lives in its feature (e.g. `cms-users/cli/`), so the top level only lists features.

**Inside every feature: the same hexagonal layers.**

```
<feature>/
├── domain/              # entities, value rules, domain errors — no NestJS, no Prisma
├── application/
│   ├── ports/           # interfaces the use cases need (abstract classes, also used as DI tokens)
│   ├── use-cases/       # one class per use case
│   └── testing/         # in-memory adapters for unit tests (excluded from the build)
├── infrastructure/      # adapters: Prisma repositories, Argon2, JWT…
├── http/                # controllers, DTOs, guards, error filter (domain error → HTTP status)
└── <feature>.module.ts  # wires ports to adapters
```

**Dependency rules:**

- `domain` depends on nothing; `application` depends on `domain` and its own ports; `infrastructure` and `http` depend inwards.
- Features depend on each other only in one direction, through exported ports and HTTP pieces. Example: `cms-users → cms-auth` (guards, roles, password hashing, session revocation); `cms-auth` doesn't know `cms-users`, and reads the accounts table through its own `CmsAccountRepository` port.
- Transactions spanning several repositories go through a **unit of work** port, so a change and its audit entry are saved atomically.
- Domain errors carry a `code`; each feature's error filter maps them to HTTP statuses.

## Testing strategy

| Level | What | How |
|---|---|---|
| Domain | Pure rules (e.g. refresh token rotation status, access policy) | Unit tests, no doubles |
| Application | Use cases | Unit tests with in-memory adapters (fast, no database; the in-memory unit of work rolls back on errors) |
| Infrastructure | Adapters with logic (e.g. Argon2 hasher) | Unit tests against the real library |
| HTTP + database | Full flows, guards, validation, Prisma adapters, SQL constraints | E2E tests against PostgreSQL |

## Consequences

- ✅ The folder tree describes the business; new features follow one template.
- ✅ Business rules are framework-free and covered by fast unit tests.
- ✅ Infrastructure (Prisma, JWT library, hashing algorithm) can change without touching use cases.
- ❌ More files per feature than a plain NestJS service.
- ❌ Cross-feature dependencies must be kept one-directional; cycles are a design smell to resolve with a port, not with `forwardRef`.
