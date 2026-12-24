# Bluty — IoT Access Control Platform

> End-to-end access control system for residential buildings: a **Flutter** mobile app, a **web CMS**, a **NestJS** backend, **ESP32** controllers, and **MQTT** messaging — designed to keep working when the network doesn't.

[Demo](#see-it-working) · [Architecture](#architecture-at-a-glance) · [Getting started](#getting-started) · [Roadmap](#roadmap)

<table align="center">
  <tr>
    <th>Over Bluetooth, no internet needed</th>
    <th>Over the internet</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/media/app-bluetooth.gif" width="260" alt="The app finds the controller nearby, connects over Bluetooth and shows that the door is open"></td>
    <td align="center"><img src="docs/media/app-internet.gif" width="260" alt="The app opens the same gate over the internet and waits for the gate to answer"></td>
  </tr>
</table>

<p align="center"><em>A real phone opening a gate on the real boards. "Door open!" shows only after the relay has fired.</em></p>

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

## See it working

### The mobile app

<table align="center">
  <tr>
    <th>Adding a person with a schedule</th>
    <th>The unit's access log</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/media/app-add-user.gif" width="260" alt="A primary resident adds a secondary member who can only enter from Monday to Wednesday, then reviews their role, schedule and accesses"></td>
    <td align="center"><img src="docs/media/app-access-log.gif" width="260" alt="The access log of the unit, filtered to show only the exits"></td>
  </tr>
</table>

<p align="center">
  <img src="docs/media/app-login.png" width="220" alt="Login with the phone number the building registered">
  <img src="docs/media/app-home.png" width="220" alt="Home, with the active contract and how long the app can work offline">
</p>

**When something fails,** the app says what happened and offers the other way in:

<table align="center">
  <tr>
    <th>No internet</th>
    <th>Bluetooth is off</th>
    <th>No gate in range</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/media/app-no-internet.png" width="220" alt="The app couldn't reach the server: it offers to retry or to open over Bluetooth"></td>
    <td align="center"><img src="docs/media/app-bluetooth-off.png" width="220" alt="The app asks to turn on Bluetooth and offers opening over the internet instead"></td>
    <td align="center"><img src="docs/media/app-no-access-nearby.png" width="220" alt="The app found no controllers nearby: it offers to search again or to open over the internet"></td>
  </tr>
</table>

### The web CMS

Contracts, the access log with its filters, and the devices of a building (sample data):

<p align="center"><img src="docs/media/cms.gif" alt="A tour of the CMS: a contract, its access log filtered by result and by person, and its devices"></p>

<details>
<summary>More screens</summary>

**A unit's members and restrictions**

<p align="center"><img src="docs/media/cms-unit.png" alt="A unit with its members, their roles and schedules, and its restrictions"></p>

**Networks, controllers and actuators**

<p align="center"><img src="docs/media/cms-devices.png" alt="The networks, controllers and actuators of a contract"></p>

</details>

### The board programmer

A desktop app that loads the firmware and each device's data over USB, then checks from the board's own log that it started well. Recorded with sample data and a simulated board. [How it works](firmware/programmer/README.md).

<p align="center"><img src="docs/media/programmer.gif" alt="The programmer: choosing a controller, detecting the board, loading it and checking that it started"></p>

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

🚧 **Status:** everything shown above works end to end and was tried on the real boards. Next: the AI assistant (M7), OTA updates on the controller and the CMS audit log viewer; the person's own history in the app is on hold.

- [x] **M1 — Core backend:** contracts, units, gates, members, roles and schedules, access decision, access events (idempotent), Docker Compose, CI.
- [x] **M2 — Device link:** MQTT commands and events, simulated device, heartbeats.
- [ ] **M3 — Web CMS:** ✅ admin login, contracts/units/members management, schedule editor, access log, devices with their networks and provisioning data. Pending: the audit log viewer (every change is already audited in the backend).
- [ ] **M3b — Mobile app:** ✅ login bound to the phone, offline sync, *My unit* (members, schedules, the unit's access log), opening over Bluetooth with the offline event queue, opening over the internet (tried with the simulated controller and on the boards). The person's own history is on hold.
- [ ] **M4 — Firmware:** ✅ ESP32 controller with BLE opening (NimBLE, HMAC challenge–response) and ESP-01 actuators driving the relay over the local network, provisioned from NVS images, unit tests in CI; online controllers over MQTT with mutual TLS (heartbeats, remote opening, BLE backup reports), tried on the boards. Pending: OTA updates on the controller. Future improvement: flash encryption on the controller, so a stolen board doesn't give away its secret and keys (it burns eFuses for good, so it's only worth it for a real installation; the ESP-01 can't have it, ADR-0012).
- [x] **M5 — Offline access:** BLE opening from the app with local access rules, 7-day sync window and event upload.
- [ ] **M6 — Cloud & observability:** AWS deployment, AWS IoT Core, metrics dashboards.
- [ ] **M7 — AI features:** natural-language assistant over access events, anomaly detection.

## Getting started

You only need Docker to run the backend, the CMS and the broker. The app and the boards are optional.

### 1. Configure

Each service reads its own env file. Create them from the examples:

```bash
cp docker/postgres/.env.example docker/postgres/.env     # PostgreSQL
cp backend/.env.example backend/.env                     # API
cp cms/.env.example cms/.env                             # CMS
```

Run this once for each secret, so every one is different:

```bash
openssl rand -base64 32 | tr '+/' '-_' | tr -d '='
```

| Variable, in `backend/.env` | Value |
|---|---|
| `CMS_JWT_SECRET` | A generated secret |
| `APP_JWT_SECRET` | Another one: the API refuses to start if both are the same |
| `DEVICE_SECRETS_KEY` | Another one. Changing it later makes the stored device secrets unreadable |
| `DATABASE_URL` | Host `postgres` when the API runs in Docker, `localhost` when it runs on your machine |

Optionally, set the same `CMS_PROXY_SECRET` in `backend/.env` and `cms/.env`, so login limits count per browser (see [cms/README.md](cms/README.md)).

### 2. Start it

```bash
docker compose up -d --build
```

This starts PostgreSQL, Redis, the MQTT broker with TLS (it creates its own certificates the first time), the API and the CMS, and applies the migrations.

| What | Where |
|---|---|
| CMS | http://localhost:3001 |
| API | http://localhost:3000 |
| Interactive API reference | http://localhost:3000/docs |

### 3. Create the first CMS user

There is no sign-up. This prints a random password once:

```bash
docker compose exec -e MQTT_URL= api node dist/cms-users/cli/create-super-admin.js \
  --email you@example.com --name "Your Name"
```

Sign in to the CMS and create a contract, its gates, a unit and its members.

### 4. Run the mobile app (optional)

Needs [FVM](https://fvm.app) and a phone or emulator; opening over Bluetooth needs a real phone.

```bash
cd mobile && fvm install
fvm flutter run --flavor dev --dart-define-from-file=config/dev.json
```

Flavors and setup: [mobile/README.md](mobile/README.md).

### 5. Build the boards (optional)

| Part | What it does |
|---|---|
| ESP32 board | The controller: takes the command over Bluetooth or MQTT |
| ESP-01S with its relay module, one per gate | The actuator: drives the gate |
| USB data cable, and a USB adapter for the ESP-01 that can boot it with GPIO0 low | To load both boards |

1. In the CMS, under **Devices**, add the Wi-Fi network, the controller and an actuator for each gate, and link them.
2. Load each board with the [programmer](firmware/programmer/README.md). The compiled firmware is in the repository, so there is nothing to build.

To build the firmware or load it by hand, see [firmware/FLASHING.md](firmware/FLASHING.md). Without boards, the backend has a [device simulator](backend/README.md#simulated-controller).

### Development

| Mode | Command |
|---|---|
| In Docker, with reload on save and a debugger on port `9229` | `docker compose -f docker-compose.local.yaml up --build` |
| API on your machine (Node.js 24+), database in Docker | See [backend/README.md](backend/README.md) |

Both Compose files share the database and ports, so run one at a time (`docker compose down` stops either). For the git hooks, run `npm install` once at the repository root.

## Contributing

- **Commits** follow [Conventional Commits](https://www.conventionalcommits.org/) (`feat(backend): …`, `fix: …`, `docs: …`), enforced by commitlint.
- **Pre-commit hook** (fast, staged files only, via lint-staged): Prettier, then oxlint and a typecheck of the backend, or ESLint and a typecheck of the CMS.
- **Pre-push hook:** backend unit tests, end-to-end tests and build; CMS unit tests, build and end-to-end tests in a browser (Playwright).
- **CI** ([GitHub Actions](.github/workflows/ci.yml)) runs everything on every push and pull request. Backend, against a real PostgreSQL: migrations, formatting, lint, typecheck, unit tests with coverage, end-to-end tests, build, and that `openapi.json` is up to date. CMS: formatting, lint, typecheck, unit tests, build, and that its API types match `openapi.json`; and Playwright end-to-end tests against the real API and database. Mobile app: that the generated code (API client from `openapi.json`, build_runner, translations) is up to date, formatting, analysis, tests and an Android prod build. Firmware: C formatting, both firmwares' unit tests on the computer, both provisioning scripts' tests and the controller's build ([firmware/README.md](firmware/README.md)). Board programmer, on Windows: its tests and the `.exe`, left to download ([firmware/programmer/README.md](firmware/programmer/README.md)). Hooks can be skipped locally; CI can't.
- Editor settings are shared through `.editorconfig`.

## License

[MIT](LICENSE)
