# Bluty — Backend API

NestJS + TypeScript API for Bluty. Architecture and decisions: [../docs/architecture.md](../docs/architecture.md).

## Requirements

- Node.js 24+
- Docker (for PostgreSQL; also the MQTT broker and Redis for the device-link e2e tests and `npm run device:simulate`)

## Setup

To run the API in Docker (production-like or with reload on save), see [Getting started](../README.md#getting-started). To run it on the host:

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

### API documentation

Outside production (or with `API_DOCS_ENABLED=true`) the API serves:

- **http://localhost:3000/docs**: interactive reference ([Scalar](https://scalar.com)). Log in with `POST /cms/auth/login`, then paste the `accessToken` into the `cms` bearer auth to try protected endpoints.
- **http://localhost:3000/openapi.json**: the raw OpenAPI 3 spec.

The spec is generated from the controllers and DTOs by the `@nestjs/swagger` CLI plugin (JSDoc comments become descriptions and examples). [`openapi.json`](openapi.json) is committed: it is the API contract the CMS and mobile app clients are generated from. After changing an endpoint or DTO, run `npm run openapi:generate`, then `npm run api:types` in `cms/` and `fvm dart run swagger_parser` followed by `fvm dart run build_runner build -d` in `mobile/` (see [mobile/README.md](../mobile/README.md)), and commit the results; CI fails if the spec or either client is outdated.

### Docker image

[`Dockerfile`](Dockerfile) stages:

| Stage | Used by | Contents |
|---|---|---|
| `deps` | the stages below | All dependencies + generated Prisma client |
| `dev` | `docker-compose.local.yaml` | Source bind-mounted; `nest start --watch --debug 0.0.0.0:9229` |
| `migrate` | both compose files | One-off `prisma migrate deploy`; the API starts only after it succeeds |
| `build` | `runtime` | Compiled `dist/` |
| `prod-deps` | `runtime` | Clean install without dev tools (no TypeScript, Vitest or Prisma CLI) |
| `runtime` | `docker-compose.yml` | `dist/` + production dependencies, runs as the non-root `node` user, with a healthcheck |

### First CMS user

The CMS has no sign-up: create the first super admin from the command line. A random password is printed once (or pass `--password` with 12+ characters to set it).

```bash
npm run cms:create-super-admin -- --email you@example.com --name "Your Name"
```

### End-to-end tests

E2E tests run against a separate `bluty_test` database configured in [`.env.test`](.env.test), the MQTT ones (`mqtt-connection`, `controller-status`, `controller-events`, `remote-opening`, `device-simulator`) against the local broker, which must be running with its certificates (see [docker/mosquitto/README.md](../docker/mosquitto/README.md)), and the Redis ones (`pending-openings`, `remote-opening`, `device-simulator`) against the local Redis (`docker compose up -d redis`). The other e2e tests don't need Redis: without `REDIS_URL` the app keeps replies in memory. They truncate every table before each case, so the setup refuses to run against any database whose name doesn't end in `_test`. Migrations are applied automatically before the suite.

If your PostgreSQL volume existed before the test database was added, create it once:

```bash
docker exec bluty-postgres createdb -U bluty bluty_test
```

## Scripts

| Script | Description |
|---|---|
| `npm start` | Start the API (`nest start`, no watch) |
| `npm run start:dev` | Start the API in watch mode |
| `npm run start:debug` | Watch mode with the Node.js inspector |
| `npm run start:prod` | Run the compiled `dist/main` (after `npm run build`) |
| `npm test` | Unit tests (Vitest) |
| `npm run test:watch` | Unit tests in watch mode |
| `npm run test:debug` | Unit tests with the inspector, waiting for a debugger, files in series |
| `npm run test:e2e` | End-to-end tests against `bluty_test` |
| `npm run test:cov` | Unit tests with coverage |
| `npm run lint` | Lint with oxlint |
| `npm run typecheck` | TypeScript type check (`tsc --noEmit`) |
| `npm run format` / `format:check` | Format / check formatting with Prettier |
| `npm run build` | Compile to `dist/` |
| `npm run cms:create-super-admin` | Create a CMS super admin |
| `npm run device:simulate` | Run a simulated `online` controller against the local broker ([below](#simulated-controller)) |
| `npm run openapi:generate` | Regenerate `openapi.json` from the code |
| `npm run prisma:generate` | Regenerate the Prisma client after editing the schema |
| `npm run db:migrate` | Create and apply a migration (`prisma migrate dev`) |
| `npm run db:studio` | Browse the database with Prisma Studio |

## Environment variables

Validated at startup ([`src/shared/config/env.validation.ts`](src/shared/config/env.validation.ts)): the API refuses to start if one is missing or invalid.

| Variable | Description | Default |
|---|---|---|
| `NODE_ENV` | `development`, `test` or `production`. API docs are disabled in production unless `API_DOCS_ENABLED` says otherwise | `development` |
| `API_DOCS_ENABLED` | Optional, `true` or `false`: serves `/docs` and `/openapi.json` or not, whatever `NODE_ENV` says. Unset: only outside production | — |
| `DATABASE_URL` | PostgreSQL connection string | — |
| `PORT` | HTTP port | `3000` |
| `CMS_JWT_SECRET` | Secret for CMS access tokens (32+ chars) | — |
| `CMS_ACCESS_TOKEN_TTL_SECONDS` | CMS access token lifetime | `900` |
| `CMS_REFRESH_TOKEN_TTL_DAYS` | CMS refresh token lifetime | `30` |
| `APP_JWT_SECRET` | Secret for app access tokens (32+ chars). Must differ from `CMS_JWT_SECRET`: the API refuses to start with the same one, or a CMS token would pass as an app token | — |
| `APP_ACCESS_TOKEN_TTL_SECONDS` | App access token lifetime | `900` |
| `APP_REFRESH_TOKEN_TTL_DAYS` | Days without opening the app before having to log in again (each refresh restarts the count) | `90` |
| `DEVICE_SECRETS_KEY` | AES-256 key that encrypts device secrets at rest: 32 random bytes as base64url (see `.env.example`). Changing it makes stored secrets unreadable | — |
| `CMS_PROXY_SECRET` | Optional, 32+ chars, same value as in `cms/.env`. Lets the CMS server pass the browser's IP (`X-Client-IP`) so login limits count per person; unset, that header is ignored | — |
| `MQTT_URL` | Optional. The MQTT broker for the `online` controllers, `mqtts://` only: `mqtts://localhost:8883` on the host, `mqtts://mosquitto:8883` inside Compose. Unset or empty: the API runs without the device link | — |
| `MQTT_CA_FILE`, `MQTT_CERT_FILE`, `MQTT_KEY_FILE` | Required with `MQTT_URL`: paths to the local CA and the API's client certificate and key, created by [`docker/mosquitto/certs.sh`](../docker/mosquitto/README.md). On the host, `../docker/mosquitto/certs/…` from `backend/`; inside Compose, the API container mounts that folder at `/certs/…`. Read at startup | — |
| `MQTT_CLIENT_ID` | The API's MQTT client id; fixed so the broker keeps its session across restarts | `bluty-backend` |
| `REDIS_URL` | Optional. Redis, `redis://` or `rediss://`: `redis://localhost:6379` on the host, `redis://redis:6379` inside Compose. Hands a controller's reply to a remote opening to the API instance waiting for it ([below](#remote-opening-wait-for-the-controller)). Unset or empty: replies stay in memory, which only works with a single API instance (logged at startup) | — |

### Device link (MQTT)

[`shared/infrastructure/mqtt/`](src/shared/infrastructure/mqtt) holds the API's connection to the broker ([ADR-0002](../docs/adr/0002-mqtt-for-device-communication.md)): mutual TLS, MQTT 5, QoS 1, JSON payloads, and the topics shared with the firmware (`topics.ts`). Features use `MqttConnection` from their own adapters, as they use `PrismaService`:

- They subscribe in `onModuleInit`; the connection opens on application bootstrap, so messages the broker kept for the API while it was down find their handlers. The session lasts a day.
- A message is acknowledged once its handlers have finished, so the broker redelivers it if the API stops halfway. A payload that isn't JSON, or a handler that fails, is logged (topic only) and acknowledged with an error code: it isn't retried. Messages are handled one at a time, in order.
- Handlers must not await `publish` or `subscribe`: mqtt.js doesn't read the broker's reply until the handler returns, so it would hang until keepalive drops the connection.
- The API doesn't wait for the broker to start, and retries every 5 s while it's down or refuses the connection. Shutting down doesn't wait for pending publishes. `publish` without `MQTT_URL` throws `MqttUnavailableError`.
- `npm run openapi:generate` and `npm run cms:create-super-admin` run with `MQTT_URL` empty: they don't need the broker.

**Controller status** (`devices/`): `ControllerStatusMonitor` subscribes to `bluty/+/status` ([topics](../docs/architecture.md#6-mqtt-topics)). A heartbeat sets the controller `online` with `lastSeenAt` (the time it arrived), and the firmware version and RSSI it reports (a field left out keeps its value); its Last Will sets it `offline`. Every 60 s, controllers still `online` without a heartbeat for 3 minutes become `offline`. Reports for unknown ids, `ble_only` controllers or with an invalid payload are logged and change nothing. Each write is a single `UPDATE`, so a heartbeat and the sweep never overwrite each other.

### Remote opening (wait for the controller)

A remote opening ([below](#remote-opening)) waits on the app's HTTP request, up to 15 s, for the controller's reply. The reply comes over MQTT to whichever API instance the broker delivers it, which may not be the one holding the request, so it goes through the `PendingOpenings` port ([`remote-opening/`](src/remote-opening)): `waitFor(eventId, timeoutMs)`, called before the command is sent, resolves with the reply or `'timeout'`; `resolve(eventId, reply)` hands it over.

- With `REDIS_URL`, `RedisPendingOpenings` publishes each reply on the Redis channel `bluty:opening-replies`, which every instance subscribes to; the one waiting for that opening takes it. A reply for a waiter on the same instance is handed over directly, so it still arrives while Redis is down. Messages on the channel that aren't replies are logged and ignored.
- Redis being down never stops the API: it starts anyway and reconnects on its own. `resolve` never throws (it's called from MQTT handlers): a reply it can't publish is logged and lost, and that request times out. Each waiter settles once; later replies, or replies nobody waits for, are dropped. On shutdown every waiter gets `'timeout'`.
- Without `REDIS_URL`, `InMemoryPendingOpenings` keeps everything in the process: fine for one instance.

### Simulated controller

[`devices/simulator/`](src/devices/simulator) is an `online` controller without hardware, for demos and tests: a plain MQTT client (not a Nest app) that speaks what the firmware speaks ([topics](../docs/architecture.md#6-mqtt-topics)). It connects to the local broker with the controller's own certificate (its id as CN; created with `docker/mosquitto/certs.sh client <id>` when missing, but the CA must exist: `certs.sh init`), client id = controller id, and a Last Will `{"online": false}`.

```bash
npm run device:simulate -- --controller <controller id> [--broker mqtts://localhost:8883]
  [--heartbeat <seconds>] [--fail actuator_unreachable|actuator_rejected] [--no-reply]
  [--delay <ms>] [--firmware <version>] [--rssi <dBm>]
npm run device:simulate -- ble-open --controller <id> --gate <id> --membership <id>
  --device <identifier> [--direction entry|exit] [--fail actuator_unreachable|actuator_rejected]
  [--broker <url>]
```

- **Running** (the first form): a heartbeat `{"online": true, "firmware", "rssi"}` on connecting (also after each reconnect) and every `--heartbeat` seconds (60 by default; firmware `simulator-1.0.0`, RSSI `-60`). Each `cmd/open` is checked as the firmware must: a malformed one is dropped and one past its `expiresAt` is ignored (both logged); otherwise, after `--delay` ms, it answers on `events/access` with `{"eventId", "channel": "remote", "gateId", "result", "reason"}`: `granted`, `failed` with the `--fail` reason, or nothing with `--no-reply` (the opening ends in `controller_timeout`). A `--delay` longer than the 15 s wait shows the late-`granted` rule. **Ctrl+C** drops the socket without a DISCONNECT, as a power cut would: the broker publishes the Last Will and the controller turns `offline` at once.
- **`ble-open`**: publishes one BLE report (a new `eventId`, `occurredAt` = now, `granted` or `failed` with `--fail`), as if a phone had just opened the gate over Bluetooth and the app never reported it, then exits. It connects with a client id of its own, so a running simulator for the same controller isn't kicked off.
- Its session is clean: commands sent while it's stopped aren't delivered when it starts again.

**Demo** (the API running with `MQTT_URL`, the broker and Redis up, a super admin):

1. In the CMS, or through the API, create a contract with a gate, a unit and a member, then a controller with connectivity `online` and an actuator on the gate, linked to that controller (the IPs only need to be unique; nothing connects to them). Note the controller's id.
2. `npm run device:simulate -- --controller <controller id> --heartbeat 10`: the controller shows `online` with its firmware and RSSI.
3. Open the gate remotely as the member (`POST /app/gates/:gateId/open`, see [Remote opening](#remote-opening)): the simulator logs the command and its answer, the request returns `granted` and the CMS access log shows the remote event. Restart it with `--fail actuator_unreachable` or `--no-reply` to see the other outcomes.
4. Ctrl+C: the controller turns `offline`, and a new remote opening fails at once with `controller_offline`.

## API

### CMS authentication and users

| Method | Path | Auth | Description |
|---|---|---|---|
| `POST` | `/cms/auth/login` | — | Email + password → access token (JWT) + refresh token. Rate-limited |
| `POST` | `/cms/auth/refresh` | — | Rotates the refresh token. Reusing a rotated token revokes all sessions, unless it was rotated less than 10 s ago (a race between two requests): then 401 `REFRESH_TOKEN_JUST_ROTATED` and nothing is revoked. One ended otherwise (logout, password change) is just refused. Rate-limited |
| `POST` | `/cms/auth/logout` | — | Revokes a refresh token |
| `GET` | `/cms/auth/me` | CMS, `technician` | Current CMS user |
| `GET` | `/cms/users` | CMS | List CMS users |
| `POST` | `/cms/users` | `super_admin` | Create a CMS user (audited) |
| `DELETE` | `/cms/users/:id` | `super_admin` | Soft-delete a CMS user and revoke its sessions (audited) |
| `POST` | `/cms/users/me/password` | CMS | Change your own password with the current one: ends every session and returns a fresh one (audited). Rate-limited |
| `PUT` | `/cms/users/:id/password` | `super_admin` | Set another user's password (not your own): ends all their sessions (audited) |

- **Rate limits** (login, refresh, own password change): 5/minute per account (login per email, refresh per session, password per user) and 20/minute per browser IP. The CMS calls the API from its server, so it forwards the browser's IP in `X-Client-IP`, believed only with `X-CMS-Proxy-Secret` = `CMS_PROXY_SECRET`; anyone else is counted by their connection's IP.
- **Roles:** `super_admin`, `staff` and `technician`. A route that names no roles (*CMS* above) is for the first two. A technician only reaches what the [board programmer](../firmware/programmer/README.md) needs: list contracts, gates, networks, controllers, their links and actuators, and read provisioning data. `test/technician.e2e-spec.ts` tries every CMS route.
- A wrong current password is `400 WRONG_CURRENT_PASSWORD`, not `401`: the session is fine.

### App authentication

Phone number + device, no password ([ADR-0007](../docs/adr/0007-device-bound-app-login.md)).

| Method | Path | Auth | Description |
|---|---|---|---|
| `POST` | `/app/auth/login` | — | Phone + device identifier → access token + refresh token. Binds the device on first login. Rate-limited |
| `POST` | `/app/auth/refresh` | — | Rotates the refresh token and extends the session. Requires the device identifier. Rate-limited |
| `POST` | `/app/auth/logout` | — | Revokes a refresh token (the device stays bound) |
| `GET` | `/app/me` | App | User, device and memberships (suspended ones included) |
| `GET` | `/cms/app-users/:userId/devices` | CMS | Devices the user has been bound to, newest first |
| `POST` | `/cms/app-users/:userId/devices/release` | CMS | Release the current device: its sessions end at once (audited) |
| `GET` | `/cms/app-users?search=&contractId=` | CMS | App users' active memberships, one row per membership (a person in two units is two rows), alphabetically. `search` matches the name (ignoring accents and case) or the phone (digits, any format); without `search` or `contractId` the list is empty. Keyset pagination |

- Login from another phone fails with `409 DEVICE_MISMATCH` until the CMS releases the current one. Concurrent first logins are serialised with a lock on the user's row, so only one phone gets bound.
- Members with every membership removed (or unknown numbers) get `401 NOT_REGISTERED`. Suspended members can log in; the app tells them when they try to open.
- App and CMS tokens use different secrets and audiences: neither works on the other's endpoints. App requests also check the device is still bound, so a release takes effect immediately.
- The device identifier is compared on the server and never returned, not even to the CMS.

### Contracts, units and gates

Managed by any CMS user (`super_admin` or `staff`). Every write is audited; deletes are soft.

| Method | Path | Description |
|---|---|---|
| `POST` / `GET` | `/cms/contracts` | Create (member limits default to 2 per role) / list active contracts |
| `GET` / `PATCH` / `DELETE` | `/cms/contracts/:contractId` | Get / update details and limits / soft-delete |
| `POST` / `GET` | `/cms/contracts/:contractId/units` | Add / list units (labels unique among active units) |
| `PATCH` / `DELETE` | `/cms/contracts/:contractId/units/:unitId` | Rename / soft-delete a unit |
| `POST` / `GET` | `/cms/contracts/:contractId/gates` | Add / list gates (names unique among active gates; `type` is `vehicle` by default, or `pedestrian`) |
| `PATCH` / `DELETE` | `/cms/contracts/:contractId/gates/:gateId` | Change a gate's name and type / soft-delete it |

### Members

| Method | Path | Description |
|---|---|---|
| `GET` | `/cms/contracts/:contractId/units/:unitId/members/lookup?phone=` | First step of adding: whether the phone has an account (its name) and is already in the unit |
| `POST` / `GET` | `/cms/contracts/:contractId/units/:unitId/members` | Add / list members (suspended ones included) |
| `PATCH` / `DELETE` | `…/members/:membershipId` | Change role and/or schedule / remove (soft delete) |
| `POST` | `…/members/:membershipId/suspend` and `/reactivate` | Suspend (no access, keeps the slot) / reactivate |

- Members have access at any time unless a `schedule` is sent: `[{ "dayOfWeek": "monday", "start": "08:00", "end": "17:00" }]`, in the contract's time zone. A window ending earlier than it starts crosses midnight and is stored as two rules. Primary members can't have a schedule.
- Phones are the app login, stored in E.164; numbers without a country code are read as Venezuelan (`0412-123-4567` → `+584121234567`). An existing app user with the same phone is reused as is.
- Adding a member, or changing their role, fails with `409 MEMBER_LIMIT_EXCEEDED` if the unit is at the contract's limit for the role. Suspended members count; removed ones don't. The unit row is locked during the check, so concurrent requests can't exceed the limit.

### Self-management from the app

Primary members manage the secondary members and employees of their own unit ([architecture, section 4.4](../docs/architecture.md)). Same endpoints and rules as the CMS, under `/app/contracts/:contractId/units/:unitId/members` with an app token:

| Method | Path | Description |
|---|---|---|
| `GET` | `…/members` and `…/members/lookup?phone=` | List members; look up a phone (partial name, e.g. "María G."; 20 per hour per user) |
| `POST` / `PATCH` / `DELETE` | `…/members` and `…/members/:membershipId` | Add, change role (secondary ↔ employee) or schedule, remove |
| `POST` | `…/members/:membershipId/suspend` and `/reactivate` | Suspend / reactivate |
| `GET`, `PUT` / `DELETE` | `…/members/:membershipId/restrictions`, `…/gates/:gateId`, `…/services/:service` | Member-level restrictions |

- Only an active, non-suspended primary of the unit can act (`403 NOT_PRIMARY_OF_UNIT`), checked again inside each transaction.
- Primary members are CMS-only (`403 MEMBER_NOT_MANAGEABLE`), and suspensions or restrictions set by the administration can't be undone from the app (`403 SET_BY_ADMINISTRATION`). Responses include `suspendedBy` / `createdByType` so the app knows which ones.
- The same use cases serve the CMS and the app with an `Actor` (CMS user or the primary's membership), which is what the audit log records.

### App sync

`GET /app/sync` (app token) returns what the app needs to open gates over BLE without internet ([architecture, section 4.2](../docs/architecture.md)), and records the sync time on the device:

- Each membership with its role, `suspended`, schedule and contract (time zone, and the limits of members per role in a unit, `max…PerUnit`, which a primary sees before adding someone), and its **effective access** (contract, unit and member restrictions already combined; each gate with its `type`, `vehicle` or `pedestrian`). The app only evaluates the schedule.
- Controllers (name as the CMS shows it, BLE name, **secret** and the gates they open), only for buildings where the user has a membership that isn't suspended.
- `validityDays` (7): the app refuses BLE opens when the last sync is older. The response is `Cache-Control: no-store`.
- The app sends its device identifier in `X-Device-Identifier`; the server compares it and never returns it. `409 DEVICE_MISMATCH` or `401` mean: log out and wipe local data, secrets included.

### Access events

The access log ([ADR-0003](../docs/adr/0003-client-generated-event-ids.md)). Event ids are generated by the app, so each event is stored once however many times it is reported.

| Method | Path | Auth | Description |
|---|---|---|---|
| `POST` | `/app/events/batch` | App + `X-Device-Identifier` | Upload up to 100 queued BLE attempts (granted, denied with reason, failed), each with its `direction` (`entry` or `exit`, as chosen in the app) |
| `GET` | `/app/events` | App | The user's own history, newest first |
| `GET` | `/app/contracts/:contractId/units/:unitId/events` | App (active primary of the unit) | The unit's log: every member's attempts, with the CMS filters except unit; anyone else gets 403 `NOT_PRIMARY_OF_UNIT` |
| `GET` | `/cms/contracts/:contractId/events` | CMS | The building's log, filtered by gate, unit, member, result, `direction`, dates and `search` (the person's name, ignoring accents and case, or phone) |

- Each uploaded event gets its own result (`stored`, `duplicate` or `rejected` with a reason), so valid events are kept and the app can empty its queue. Rejected: not the user's membership, gate of another building, a reason that doesn't fit the result, more than 5 minutes in the future or more than 30 days old.
- Ingestion is one `INSERT … ON CONFLICT` that applies the ADR's merge rules, where the app always wins: a repeated app report only refreshes the names the app showed, keeping the first result and the time; an app report for an event only the controller had sent also replaces its result and reason. An id that belongs to another member or gate, or to a remote opening (channel `remote`, even of the same member and gate), is never overwritten (`event_id_conflict`).
- **From controllers** (MQTT, `bluty/{id}/events/access`, [payload](../docs/architecture.md#6-mqtt-topics)): the backup for when the app never reports. Stored with the controller's result and the names from the backend's data (`snapshotFromApp: false`); if the app already reported, it only sets `reportedByDevice`; an id of another member or gate, or of a remote opening, is left alone (`event_id_conflict`, logged). A controller may only report gates whose actuator is linked to it, for members of the gate's contract, in the same time window; anything else (or a payload that isn't an event) is logged and ignored.
- Lists use keyset pagination (`cursor` from `nextCursor`), stable while new events arrive.
- Name searches use a column without accents in lower case, and names and phones have trigram indexes, so "contains" searches stay fast on a large log ([ADR-0009](../docs/adr/0009-searching-people-by-name-and-phone.md)).

### Remote opening

Opening a gate over the internet, through its controller ([ADR-0015](../docs/adr/0015-remote-opening.md), [architecture, section 4.1](../docs/architecture.md#41-remote-open-online)). Its own OpenAPI tag, `App: remote opening`, from which the mobile app generates its own client (`AppRemoteOpeningClient`).

| Method | Path | Auth | Description |
|---|---|---|---|
| `POST` | `/app/gates/:gateId/open` | App + `X-Device-Identifier` | `{eventId, membershipId, direction}` → `200 {eventId, result, reason}`, once the controller answers or after 15 s. 10 requests per minute per user |

- In order: the bound device (`409 DEVICE_MISMATCH`); the membership must be the user's (`404 MEMBERSHIP_NOT_FOUND`) and the gate exist, not deleted, in the membership's contract (`404 GATE_NOT_FOUND`); an `eventId` already stored for the same member, gate and channel `remote` is a retry and sends nothing: while the first request still waits for the controller (the row is the provisional `controller_timeout` and less than 15 s passed since it), the retry joins that wait and gets the same reply (if its wait ends without one, it answers what the first request stored by then: the reply may have reached the first request just before the retry joined); otherwise it returns the stored outcome. An `eventId` of any other event → `409 EVENT_ID_TAKEN`. Then the access rules (`evaluateAccess` with channel `remote`, the member's restrictions, a `remote_open` service restriction included, and the contract's time zone).
- **The backend records every attempt itself** (channel `remote`, `occurredAt` = the server's time of the request, the bound device's identifier, names from the backend's data, `reportedByApp: true`): the app doesn't queue remote opens. Denied → `denied` with the rule's reason, at once.
- The command goes to one controller linked to the gate's actuator, with `connectivity` and `status` `online`, the one heard from last. None, or the API runs without `MQTT_URL` or is disconnected from the broker → `failed · controller_offline`, at once, nothing sent.
- Otherwise the attempt is stored as `failed · controller_timeout` first (a crash while waiting leaves that), the wait is registered (`PendingOpenings.waitFor`), and then `cmd/open {eventId, gateId, direction, expiresAt}` is published, `expiresAt` being epoch ms when the wait ends. The publish itself is bounded by the same wait. The reply sets `granted` or `failed` with the controller's reason (`actuator_unreachable`, `actuator_rejected`); no reply → stays `controller_timeout`.
- **Controller reports** (`bluty/{id}/events/access` with `"channel": "remote"`, [payload](../docs/architecture.md#6-mqtt-topics)) are handled by `RemoteReportsListener`; the BLE listener skips them, and it skips BLE ones. A report counts only for a gate whose actuator is linked to that controller and an event of channel `remote` on that gate; it always sets `reportedByDevice`. **A late `granted` turns a stored `controller_timeout` into `granted`**; any other late report changes nothing else. Then it wakes the waiting request, on whichever instance holds it. Invalid or not allowed reports are logged and ignored.
- The wait (15 s) is the `REMOTE_OPENING_TIMEOUT_MS` provider; the e2e tests shorten it.

### Restrictions

Gates and services (`remote_open`, `ble_open`) are allowed by default. A restriction denies them at one of three levels: the whole contract, a unit, or a single member. The same routes exist under each level's path:

| Method | Path (under `/cms/contracts/:contractId`, `…/units/:unitId` or `…/members/:membershipId`) | Description |
|---|---|---|
| `GET` | `…/restrictions` | Restrictions set at that level |
| `PUT` / `DELETE` | `…/restrictions/gates/:gateId` | Restrict / lift a gate |
| `PUT` / `DELETE` | `…/restrictions/services/:service` | Restrict / lift a service |
| `GET` | `/cms/contracts/:contractId/units/:unitId/members/:membershipId/access` | Effective access: each gate and service, allowed or not, and the level that blocks it |

- The most restrictive level wins; a lower level can't re-enable what a higher one restricted. When several levels restrict the same item, `restrictedAt` reports the widest one.
- `PUT` is idempotent (`204` either way, audited once). `DELETE` only lifts a restriction set at that exact level; otherwise `404 RESTRICTION_NOT_FOUND`.
- A gate from another contract, or a deleted one, is `404 GATE_NOT_FOUND`.

### Devices

ESP32 controllers and ESP-01 actuators of a contract ([ADR-0006](../docs/adr/0006-controller-and-actuator-devices.md)), and the Wi-Fi networks they join ([ADR-0014](../docs/adr/0014-actuator-http-api-and-local-provisioning.md)). **Super admins only**, reads included: a wrong change stops gates from opening (`403` for staff). A `technician` only reads what programming a board needs: the lists and the provisioning data.

| Method | Path | Description |
|---|---|---|
| `POST` / `GET` | `/cms/contracts/:contractId/controllers` | Register (returns its secret, once) / list controllers |
| `PATCH` / `DELETE` | `…/controllers/:controllerId` | Change name, description, IP, network or connectivity / delete with its links |
| `POST` | `…/controllers/:controllerId/rotate-secret` | New secret for the BLE challenge–response (returned once) |
| `POST` | `…/controllers/:controllerId/provisioning` | The current secret (not rotated), gate ids, its IP, its network (`ssid`, `password`, `netmask`, `gateway`), its `connectivity` (an `online` one also takes the MQTT broker and certificate flags of `tools/provision.py`) and its linked actuators with their pair keys, to provision the ESP32; asks for the caller's password, rate-limited per user, audited ([ADR-0013](../docs/adr/0013-provisioning-data-without-rotating.md), [ADR-0014](../docs/adr/0014-actuator-http-api-and-local-provisioning.md)) |
| `GET` | `…/controllers/:controllerId/actuators` | Actuators the controller may drive |
| `POST` / `DELETE` | `…/controllers/:controllerId/actuators/:actuatorId` | Link two devices on the same network (returns the pair's key) / unlink |
| `POST` | `…/controllers/:controllerId/actuators/:actuatorId/rotate-key` | New key for the pair (returned once) |
| `POST` / `GET` | `/cms/contracts/:contractId/actuators` | Install an actuator on a gate / list actuators |
| `PATCH` / `DELETE` | `…/actuators/:actuatorId` | Change its IP or network / delete with its links |
| `POST` | `…/actuators/:actuatorId/provisioning` | Its IP, its network and its linked controllers with their pair keys, to provision the ESP-01; same controls as a controller's |
| `POST` / `GET` | `/cms/contracts/:contractId/device-networks` | Add a network (`name`, `ssid`, `password`, `netmask`, `gateway`) / list them, without passwords |
| `PATCH` / `DELETE` | `…/device-networks/:networkId` | Change it (the password only when sent) / delete it while no device is on it (`409 NETWORK_IN_USE`) |
| `POST` | `…/device-networks/:networkId/password` | Its Wi-Fi password; asks for the caller's password, rate-limited per user, audited |

- The backend generates each controller's BLE name, MQTT thing name (`online` only) and secret, and a key per controller–actuator pair. Secrets, keys and Wi-Fi passwords are stored encrypted (AES-256-GCM with `DEVICE_SECRETS_KEY`), returned only when generated or through the password-confirmed routes above, with `Cache-Control: no-store`, and never written to the audit log (a network update only records `passwordChanged`).
- A network's SSID takes 1 to 32 bytes in UTF-8 (802.11 counts bytes, so `ñ` counts twice) with no control characters, as the provisioning scripts accept it (`400`). Its netmask must be contiguous and at least /8 (`400 INVALID_NETMASK`), and its gateway a host of the network it defines (`400 INVALID_GATEWAY`).
- Each controller and actuator can be anchored to one of its contract's networks (`networkId`, optional; `404 NETWORK_NOT_FOUND`). Its IP must be a host of that network other than the gateway (`400 IP_OUTSIDE_NETWORK`), and a network's netmask or gateway can't change so that a device falls outside (`409 DEVICE_IP_OUTSIDE_NETWORK`). Links only join devices on the same network (`409 DIFFERENT_NETWORK`, `409 DEVICE_WITHOUT_NETWORK`), and a linked device can't change network until unlinked (`409 DEVICE_LINKED_IN_NETWORK`). Devices without a network can't be provisioned (`409 DEVICE_WITHOUT_NETWORK`).
- IP addresses are unique across a contract's controllers **and** actuators, since they share the site's network (`409 IP_ADDRESS_TAKEN`). Device changes lock the contract's row, so concurrent requests can't take the same IP.
- One actuator per gate (`409 GATE_ALREADY_HAS_ACTUATOR`), and a gate can't be deleted while it has one (`409 GATE_HAS_ACTUATOR`).
- Devices are deleted for real: no history points to them, and the audit log keeps a snapshot.
- Each controller includes its MQTT `status` (`online` / `offline`), `lastSeenAt`, `firmwareVersion` and `rssi` (Wi-Fi signal in dBm), kept up to date by its heartbeats ([Device link](#device-link-mqtt)).

Deleting a contract doesn't touch its units and gates: every unit and gate operation checks that the contract is active, so they become inaccessible with it. The full reference is at `/docs`.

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
├── app-auth/                # app login bound to one phone, app sessions, device release from the CMS
├── app-sync/                # what the app downloads to open gates over BLE offline
├── access-events/           # access log: idempotent ingestion, CMS log and app history
├── contracts/               # contracts and member limits
├── units/                   # units of a contract; depends on contracts
├── gates/                   # gates of a contract; depends on contracts
├── memberships/             # app users, members of units, roles, schedules, limits
├── restrictions/            # gate and service restrictions at three levels, effective access
├── devices/                 # ESP32 controllers, ESP-01 actuators, links and their keys, device networks
│   └── simulator/               # simulated online controller + device:simulate command
├── remote-opening/          # opening over the internet: POST /app/gates/:id/open, cmd/open, controller replies, PendingOpenings (Redis or in memory); depends on access-events, restrictions, app-auth
├── access/
│   └── domain/              # access decision: evaluateAccess(), schedules
├── health/                  # GET /health
├── shared/                  # cross-feature kernel
│   ├── domain/                  # DomainError, email, phone and text normalisation, person search, refresh token rules
│   ├── application/ports/       # Clock, AuditTrail, SecretCipher
│   ├── infrastructure/          # PrismaService, MqttConnection, SystemClock, PrismaAuditTrail, AesGcmSecretCipher
│   ├── config/                  # environment validation
│   ├── http/                    # base error filter (domain error → HTTP status), OpenAPI setup and generator, client IP
│   └── testing/                 # fake secret cipher, fixed clock, in-memory audit trail for unit tests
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
| Adapters | `*/infrastructure/*.spec.ts`, `shared/infrastructure/mqtt/*.spec.ts` | No |
| HTTP, config and wiring | `cms-auth/http/*.spec.ts` (rate limits, roles guard), `shared/http/client-ip.spec.ts`, `shared/config/env.validation.spec.ts`, `remote-opening/remote-opening.module.spec.ts` | No |
| Full HTTP flows | `test/*.e2e-spec.ts` | `bluty_test` |
| MQTT connection | `test/mqtt-connection.e2e-spec.ts`, against the local broker (`docker compose up -d mosquitto`) | No |
| Controller status and reports | `test/controller-status.e2e-spec.ts`, `test/controller-events.e2e-spec.ts`: heartbeats, Last Will and BLE reports over the local broker | `bluty_test` |
| Remote opening replies over Redis | `test/pending-openings.e2e-spec.ts`, against the local Redis (`docker compose up -d redis`), on a channel of its own | No |
| Remote opening end to end | `test/remote-opening.e2e-spec.ts`: HTTP, the local broker and Redis (on a channel of its own), a simulated controller with its own certificate, a 1.5 s wait | `bluty_test` |
| Simulated controller | `devices/simulator/*.spec.ts` (payloads, command checks, arguments) and `test/device-simulator.e2e-spec.ts`: the `SimulatedController` against the whole app, the local broker and Redis (heartbeat, remote answers, Last Will, BLE report) | `bluty_test` |
