# Bluty — IoT Access Control Platform

> End-to-end access control system for residential buildings: a **Flutter** mobile app, a **web CMS**, a **NestJS** backend, **ESP32** controllers, and **MQTT** messaging — designed to keep working when the network doesn't.

🚧 **Status:** the backend, the CMS and offline opening work end to end: the app opens a gate over Bluetooth with no internet, the ESP32 controller checks the signed command and tells the gate's ESP-01 actuator to pulse its relay, tried on the real boards. The device link over MQTT works end to end too: an `online` controller reports its status and events to the backend, and the app opens over the internet, tried on the boards. Next: OTA updates on the controller and the CMS audit log viewer; the person's own history in the app is on hold. See [the roadmap](#roadmap), [docs/architecture.md](docs/architecture.md) and the [Architecture Decision Records](docs/adr/).

---

## The problem

Residential complexes and small offices control gates and doors with remotes, keypads or cards that are hard to manage: credentials can't be revoked remotely, there is no reliable access log, and cloud-based alternatives stop working when the internet goes down.

## What Bluty does

- **Open from the app** — residents open authorised gates from their phone, over the internet or via **Bluetooth Low Energy** when there is no connectivity.
- **Manage access from a CMS** — administrators organise each contract (building) into units (apartments) and members:
  - **Primary** residents: always allowed in and out, unless suspended.
  - **Secondary** members and **employees**: `always`, or restricted to weekly schedules (day + start/end time).
- **Self-management** — primary residents create, edit and remove their unit's secondary members and employees from the app, including schedules and gate restrictions.
- **Restrictions at three levels** — disable services (remote or Bluetooth opening) or specific gates for a whole building, a single apartment or one person.
- **Fast changes** — suspensions, restrictions and schedule changes apply immediately to remote opens, and to Bluetooth opens at the phone's next sync (at most 7 days: after that the app refuses to open until it syncs). Controllers hold no access rules, so there is nothing to update on them.
- **Reliable audit log** — every access attempt is recorded exactly once, even when the same event is reported by both the phone and the controller, or arrives hours later after an outage.
- **Device health** — controllers report heartbeats and status so offline devices are detected quickly.

## Architecture at a glance

```mermaid
flowchart LR
    App["📱 Mobile App<br/>(Flutter)"] -- HTTPS / REST --> API["Backend API<br/>(NestJS + TypeScript)"]
    CMS["🖥️ Web CMS<br/>(admins)"] -- HTTPS / REST --> API
    App -- BLE --> ESP["🔌 Controller<br/>(ESP32 · ESP-IDF)"]
    API <--> DB[("PostgreSQL")]
    API <-- MQTT over TLS --> Broker["MQTT Broker<br/>(Mosquitto · AWS IoT Core planned)"]
    ESP <-- MQTT over TLS --> Broker
    ESP -- "Local network" --> Relay["⚡ Actuators<br/>(ESP-01 + relay, one per gate)"]
```

Full details: [docs/architecture.md](docs/architecture.md).

## Key engineering challenges

| Challenge | Approach |
|---|---|
| Same event reported twice (app + device) or retried | Event IDs generated at the origin + idempotent inserts — [ADR-0003](docs/adr/0003-client-generated-event-ids.md) |
| Opening a gate with no internet | The app applies the access rules and opens via BLE with an HMAC challenge–response, so the device secret never travels over the air; the controller stays a simple actuator — [ADR-0004](docs/adr/0004-ble-challenge-response.md) |
| Several gates per site with cheap hardware | One ESP32 controller forwards commands over the local network to an ESP-01 relay per gate — [ADR-0006](docs/adr/0006-controller-and-actuator-devices.md) |
| Role and schedule rules enforced both online and offline | Simple weekly rules evaluated identically in the backend and in the app — [ADR-0005](docs/adr/0005-role-based-access-with-weekly-schedules.md) |
| Reliable device messaging over unstable networks | MQTT with QoS 1, Last Will and mutual TLS; open commands expire after 15 s, so one missed while offline is never run late — [ADR-0002](docs/adr/0002-mqtt-for-device-communication.md) |
| Access log for sites without internet | The app queues BLE events and uploads them when the phone is back online |

## Tech stack

| Layer | Technology |
|---|---|
| Mobile | Flutter, Dart, Bloc, Drift, BLE |
| Web CMS | Next.js, TypeScript |
| Backend | NestJS, TypeScript, PostgreSQL |
| Messaging | MQTT (Mosquitto with mutual TLS; AWS IoT Core planned for the cloud, M6) |
| Firmware | C, FreeRTOS: ESP-IDF v6.1 with NimBLE (ESP32 controller); ESP8266_RTOS_SDK (ESP-01 relay actuators) — [ADR-0012](docs/adr/0012-firmware-stack-and-provisioning.md) |
| Infrastructure | Docker Compose, GitHub Actions; AWS deployment planned (M6) |
| Planned | Python telemetry service, observability (Prometheus/Grafana), AI assistant (LLM + tools) |

## Repository layout

```
bluty/
├── backend/     # NestJS API
├── mobile/      # Flutter app                 (in progress)
├── cms/         # Web admin CMS (Next.js)
├── firmware/    # ESP32 + ESP-01 firmware, and the desktop programmer
├── docker/      # PostgreSQL and MQTT broker config (the Compose files are at the root)
└── docs/        # Architecture and ADRs
```

## Roadmap

- [x] **M1 — Core backend:** contracts, units, gates, members, roles and schedules, access decision, access events (idempotent), Docker Compose, CI.
- [x] **M2 — Device link:** MQTT commands and events, simulated device, heartbeats.
- [ ] **M3 — Web CMS:** ✅ admin login, contracts/units/members management, schedule editor, access log, devices with their networks and provisioning data. Pending: the audit log viewer (every change is already audited in the backend).
- [ ] **M3b — Mobile app:** ✅ login bound to the phone, offline sync, *My unit* (members, schedules, the unit's access log), opening over Bluetooth with the offline event queue, opening over the internet (tried with the simulated controller and on the boards). The person's own history is on hold.
- [ ] **M4 — Firmware:** ✅ ESP32 controller with BLE opening (NimBLE, HMAC challenge–response) and ESP-01 actuators driving the relay over the local network, provisioned from NVS images, unit tests in CI; online controllers over MQTT with mutual TLS (heartbeats, remote opening, BLE backup reports), tried on the boards. Pending: OTA updates on the controller. Future improvement: flash encryption on the controller, so a stolen board doesn't give away its secret and keys (it burns eFuses for good, so it's only worth it for a real installation; the ESP-01 can't have it, ADR-0012).
- [x] **M5 — Offline access:** BLE opening from the app with local access rules, 7-day sync window and event upload.
- [ ] **M6 — Cloud & observability:** AWS deployment, AWS IoT Core, metrics dashboards.
- [ ] **M7 — AI features:** natural-language assistant over access events, anomaly detection.

## Getting started

Requirements: Docker. Node.js 24+ only for option 3 and the git hooks.

**Configuration.** Each service reads its own env file; create them once from the examples:

```bash
cp docker/postgres/.env.example docker/postgres/.env     # postgres container
cp backend/.env.example backend/.env                     # API (container or host)
cp cms/.env.example cms/.env                             # CMS (container or host)
```

In `backend/.env`, set your own `CMS_JWT_SECRET` and `APP_JWT_SECRET` (both required, at least 32 characters each, and different: the API refuses to start with the same one) and `DEVICE_SECRETS_KEY` (required: 32 random bytes as base64url, 43 characters; changing it later makes the stored device secrets unreadable), and point `DATABASE_URL` to where the API runs: host `postgres` for options 1 and 2 (inside Docker), `localhost` for option 3. Optionally set the same random `CMS_PROXY_SECRET` in `backend/.env` and `cms/.env`, so login limits count per browser (see [cms/README.md](cms/README.md)).

**1. Run everything (production-like)**: PostgreSQL, the MQTT broker (TLS on port `8883`, with its certificates created on the first start, see [docker/mosquitto/README.md](docker/mosquitto/README.md)), Redis (port `6379`, hands controllers' replies to the API instance waiting for them), migrations and the compiled API in a non-root image.

```bash
docker compose up -d --build
```

**2. Develop in Docker**: same stack, but the API runs from the source with reload on save and a debugger on port `9229` (VS Code: *Attach to API (Docker)*).

```bash
docker compose -f docker-compose.local.yaml up --build
```

**3. Develop on the host**: only PostgreSQL in Docker; see [backend/README.md](backend/README.md).

```bash
docker compose up -d postgres
cd backend && npm install && npm run db:migrate && npm run start:dev
```

In every mode the API is at **http://localhost:3000**, with the interactive API reference at **/docs**, and the CMS (options 1 and 2) at **http://localhost:3001**; the first CMS user is created from the command line ([backend/README.md](backend/README.md#first-cms-user)). The OpenAPI contract is versioned in [`backend/openapi.json`](backend/openapi.json). Options 1 and 2 share the database and use port 3000, so run one at a time (`docker compose down` stops either).

**Mobile app:** with the API running, `cd mobile && fvm install && fvm flutter run --flavor dev --dart-define-from-file=config/dev.json`; flavors and setup in [mobile/README.md](mobile/README.md).

For the git hooks, run `npm install` once at the repository root.

## Contributing

- **Commits** follow [Conventional Commits](https://www.conventionalcommits.org/) (`feat(backend): …`, `fix: …`, `docs: …`), enforced by commitlint.
- **Pre-commit hook** (fast, staged files only, via lint-staged): Prettier, then oxlint and a typecheck of the backend, or ESLint and a typecheck of the CMS.
- **Pre-push hook:** backend unit tests, end-to-end tests and build; CMS unit tests, build and end-to-end tests in a browser (Playwright).
- **CI** ([GitHub Actions](.github/workflows/ci.yml)) runs everything on every push and pull request. Backend, against a real PostgreSQL: migrations, formatting, lint, typecheck, unit tests with coverage, end-to-end tests, build, and that `openapi.json` is up to date. CMS: formatting, lint, typecheck, unit tests, build, and that its API types match `openapi.json`; and Playwright end-to-end tests against the real API and database. Mobile app: that the generated code (API client from `openapi.json`, build_runner, translations) is up to date, formatting, analysis, tests and an Android prod build. Firmware: C formatting, both firmwares' unit tests on the computer, both provisioning scripts' tests and the controller's build ([firmware/README.md](firmware/README.md)). Board programmer, on Windows: its tests and the `.exe`, left to download ([firmware/programmer/README.md](firmware/programmer/README.md)). Hooks can be skipped locally; CI can't.
- Editor settings are shared through `.editorconfig`.