# Architecture

This document describes the target architecture of Bluty. Decisions with meaningful trade-offs are recorded as [ADRs](adr/).

## 1. Scope and assumptions

**Domain:**
- A **contract** is a customer site, e.g. a residential building. It has one or more **gates** (vehicle gate, pedestrian door, barrier) and is divided into **units** (apartments).
- Each unit has **members** with one of three roles:
  - **Primary** — the main residents. Always allowed to enter and exit, unless their access is suspended.
  - **Secondary** — e.g. relatives or tenants. Access follows a **schedule**.
  - **Employee** — e.g. housekeepers or caretakers. Access follows a **schedule**.
- A schedule is either **`always`** (no time restriction, the default) or a set of **weekly rules**: day of week + start time + end time.
- **Administrators** manage contracts, units, members and schedules from a **web CMS**.
- **Primary** members can also manage the secondary members and employees **of their own unit** from the mobile app (create, edit, delete, schedules, gate restrictions).
- Each site has two kinds of devices, both simple and with **no business logic** (no users, roles, schedules or restrictions):
  - **Controller (ESP32):** receives open commands from the app (BLE) or from the internet (MQTT) and forwards them over the site's **local network** to the right actuator. One controller can drive **one or several gates**, and one gate can be opened from **several controllers** placed in different spots (e.g. one at each side of a long driveway). The command says which gate to open.
  - **Actuator (ESP-01 + relay):** one per gate. Opens the gate when one of its controllers passes an HMAC **challenge–response** with the key of that controller–actuator pair, and only accepts requests from the IPs of its controllers.
  - Both have a **static IP** set in their firmware, and should sit on a **dedicated Wi-Fi network** separate from residents ([ADR-0006](adr/0006-controller-and-actuator-devices.md)).
- Controllers work in one of two **connectivity modes**:
  - **`online`** — connected to the internet via MQTT; supports remote opening and BLE.
  - **`ble_only`** — no internet at the site; gates are opened only via BLE.
- Members open gates from the **mobile app**, remotely (internet, `online` devices only) or in front of the gate (BLE). For BLE opens, **the app** applies the access rules using data synced from the backend.

**Out of scope for now:** multi-tenant billing, cameras, license-plate recognition, visitor QR passes, hardware design.

**Non-functional goals:**
| Goal | Target |
|---|---|
| Remote open latency (tap → relay) | p95 < 1.5 s on a normal connection |
| Event durability | No access event is lost; each is stored exactly once |
| Offline operation | Gate can be opened via BLE with no internet at the site; the phone needs to sync at least once every 7 days |
| Revocation | Suspended access stops working remotely immediately, and via BLE at the next app sync (or after 7 days without sync) |

## 2. Components

```mermaid
flowchart TB
    subgraph Clients
        App["Mobile App (Flutter)<br/>- Residents & employees<br/>- Remote open / BLE open<br/>- Access rules for BLE opens<br/>- Local cache & event queue"]
        CMS["Web CMS (Next.js)<br/>- Administrators<br/>- Contracts, units, gates<br/>- Members & schedules<br/>- Access log<br/>- Devices & provisioning data<br/>- App users<br/>- CMS users & own account"]
    end

    subgraph Cloud
        API["Backend API (NestJS)<br/>- Auth (JWT)<br/>- Contracts / Units / Gates<br/>- Memberships & schedules<br/>- Access decision<br/>- Access events<br/>- Device registry"]
        DB[("PostgreSQL")]
        Redis[("Redis")]
        Broker["MQTT Broker<br/>Mosquitto (local) / AWS IoT Core (cloud)"]
    end

    subgraph Site
        ESP["ESP32 Controller 1 (ESP-IDF)<br/>- MQTT client (mTLS, online mode)<br/>- BLE GATT server<br/>- Challenge–response (HMAC)<br/>- Forwards commands to actuators"]
        ESP2["ESP32 Controller 2<br/>(other position)"]
        Act1["ESP-01 Actuator (gate A)<br/>- Static IP<br/>- Challenge–response (HMAC)<br/>- Relay → gate motor"]
        Act2["ESP-01 Actuator (gate B)"]
    end

    App -- "HTTPS (REST + JWT)" --> API
    CMS -- "HTTPS (REST + JWT)" --> API
    App -- "BLE (GATT)" --> ESP
    API --- DB
    API --- Redis
    API <-- "MQTT/TLS" --> Broker
    ESP <-- "MQTT/TLS (X.509)" --> Broker
    ESP -- "Local network (HTTP, HMAC challenge)" --> Act1
    ESP -- "Local network" --> Act2
    ESP2 -- "Local network" --> Act1
```

| Component | Responsibility | Tech |
|---|---|---|
| Mobile app | Opening gates (remote and BLE); applies access rules for BLE opens using synced data; the unit's access log for primary members (the person's own history is on hold); offline event queue | Flutter, BLE |
| Web CMS | Administration: contracts, units, gates, members, roles, schedules, suspensions, access log; devices (networks, controllers, actuators, their links, provisioning data, each controller's status, firmware and Wi-Fi signal); app users (search, releasing their phone); CMS users (list; `super_admin` creates and deletes them and resets their passwords) and the signed-in user's own account (changing their password) | Next.js, TypeScript |
| Backend API | Source of truth; access decisions for remote opens; syncs permissions and device secrets to authorised apps; sends device commands | NestJS, TypeScript |
| PostgreSQL | Persistent storage; idempotent event ingestion | PostgreSQL |
| Redis | Hands a controller's reply to a remote opening to the API instance waiting for it (pub/sub, nothing stored) | Redis |
| MQTT broker | Reliable pub/sub between backend and devices | Mosquitto → AWS IoT Core |
| ESP32 controller | Validates the BLE challenge–response or MQTT command and forwards it to the actuator of the requested gate; reports events and status when online | C, ESP-IDF v6.1 (NimBLE), FreeRTOS — [ADR-0012](adr/0012-firmware-stack-and-provisioning.md) |
| ESP-01 actuator | Opens its gate's relay after an HMAC challenge–response with its controller (source IP filtered) | C, ESP8266_RTOS_SDK v3.4, FreeRTOS — [ADR-0012](adr/0012-firmware-stack-and-provisioning.md) |

## 3. Access rules

Decision recorded in [ADR-0005](adr/0005-role-based-access-with-weekly-schedules.md).

A member may open a gate at time `t` through a channel (`remote` or `ble`) when **all** of these hold:

1. The member belongs to a unit of the gate's contract.
2. The membership is **active** (not suspended, and `t` within `valid_from` / `valid_until` if set).
3. The **service** for the channel (`remote_open` or `ble_open`) is **not restricted** at contract, unit or membership level.
4. The **gate** is **not restricted** at contract, unit or membership level. By default a member can use **every gate of the contract**.
5. The role allows it at `t`:
   - **Primary:** always allowed.
   - **Secondary / Employee:** schedule mode is `always`, **or** at least one weekly rule matches `t`.

Schedule evaluation:
- Times are evaluated in the **contract's time zone** (stored as an IANA name, e.g. `Europe/Dublin`), not the server's or the phone's.
- A rule matches when the weekday of `t` equals the rule's day and `start_minute <= minute_of_day(t) < end_minute` (minutes since local midnight; end is exclusive, 1440 = end of day).
- A member can have **several rules**, including several on the same day (e.g. Mon 08:00–12:00 and Mon 14:00–18:00).
- Ranges crossing midnight (e.g. 22:00–06:00) are expressed as two rules (22:00–24:00 on day N and 00:00–06:00 on day N+1), so each rule is a simple range check.
- The same rules run in the **backend** (remote opens) and in the **app** (BLE opens), tested against the same cases.

Examples (contract with a **Main gate** and a **Pedestrian door**):
| Member | Role | Schedule | Restricted gates | Main gate, Mon 10:00 | Pedestrian, Mon 10:00 | Pedestrian, Sat 10:00 |
|---|---|---|---|---|---|---|
| Ana | Primary | — | — | ✅ | ✅ | ✅ |
| Pedro | Primary | — | Main gate | ❌ | ✅ | ✅ |
| Luis | Secondary | `always` | — | ✅ | ✅ | ✅ |
| Marta | Employee | Mon–Fri 08:00–17:00 | Main gate | ❌ | ✅ | ❌ |
| Marta (suspended) | Employee | Mon–Fri 08:00–17:00 | Main gate | ❌ | ❌ | ❌ |

Gate restrictions apply to **all roles**, including primary members.

### 3.1 Restrictions at three levels

Services and gates are **allowed by default**. Admins (and primary members, within limits) remove them by adding **restrictions** (deny lists) at one of three levels:

| Level | Example | Affects |
|---|---|---|
| **Contract** | No remote opening in the whole building | Every unit and member of the contract |
| **Unit** | Apartment 4B can't use the main gate | Every member of that unit |
| **Membership** | Employee Marta can't open via BLE | Only that member in that unit |

Restrictable services: `remote_open` (opening over the internet) and `ble_open` (opening via Bluetooth).

Rules:
- **The most restrictive wins.** A restriction at any level denies; a lower level can't re-enable what a higher level restricted. To allow it again, remove the restriction at the level where it was set.
- The deny reason includes the **level** (e.g. `service_restricted` at `contract` level), so the app and CMS can tell the user why they can't open and who can change it. When the same restriction exists at several levels, the widest one is reported.
- Service restrictions are checked before gate restrictions.
- Evaluation **fails closed**: an unknown channel, role or schedule mode denies access.

### 3.2 Member limits per unit

- Each contract defines **how many members of each role a unit can have** (`max_primary_per_unit`, `max_secondary_per_unit`, `max_employee_per_unit`). They are set when the contract is created and can be changed at any time by `super_admin` or `staff`.
- The limit is checked **when a member is added** (from the CMS or the app) and when a member's role is changed (e.g. secondary → employee checks the employee limit). If the unit is already at or above the limit configured **at that moment**, the request fails with:
  - HTTP `409 Conflict`, code `MEMBER_LIMIT_EXCEEDED`
  - message: *"Unit 4B already has 2 of 2 secondary members allowed by this contract."*
- **Lowering a limit never removes existing members.** If a unit ends up above the new limit, current members keep their access, but no new members of that role can be added until the count drops below the limit.
- What counts towards the limit: active and suspended memberships of that role. Soft-deleted memberships don't count.
- **Concurrency:** the count and the insert run in the same transaction with a lock on the unit row (`SELECT ... FOR UPDATE`), so two simultaneous requests can't both pass the check and exceed the limit. An e2e test fires five concurrent requests at a unit with room for one and asserts exactly one succeeds.
- **Phones** (the app login) are stored in E.164. Numbers entered without a country code are read as Venezuelan (+58).

## 4. Key flows

### 4.1 Remote open (online)

```mermaid
sequenceDiagram
    participant App
    participant API
    participant Broker as MQTT Broker
    participant ESP as ESP32
    participant Act as ESP-01

    App->>App: generate eventId (UUID v4)
    App->>API: POST /app/gates/{id}/open {eventId, membershipId, direction}
    API->>API: check JWT + bound device + membership + role + schedule + restrictions
    API->>API: pick the gate's online controller heard from last
    API->>API: record the attempt as failed · controller_timeout
    API->>API: wait for the reply (PendingOpenings, through Redis)
    API->>Broker: publish cmd/open {eventId, gateId, direction, expiresAt}
    Broker->>ESP: deliver (QoS 1)
    ESP->>ESP: check expiresAt, look up the gate's actuator
    ESP->>Act: challenge–response over the local network (ADR-0006)
    Act->>Act: HMAC valid + from controller IP → relay
    ESP->>Broker: publish events/access {eventId, channel: "remote", gateId, result, reason}
    Broker->>API: deliver (to any API instance)
    API->>API: update the event, wake the waiting request
    API-->>App: {eventId, result, reason} (or controller_timeout after 15 s)
```

Notes ([ADR-0015](adr/0015-remote-opening.md)):
- The request **waits for the controller's reply**, up to **15 s**; commands **expire** at the same time (`expiresAt`), so a delayed message never opens a gate later.
- **The backend records every remote attempt** (channel `remote`): denied ones with the rule's `reason`, at once; `failed · controller_offline` at once when no controller of the gate is online; otherwise stored as `failed · controller_timeout` before publishing, then updated with the reply (`granted`, or `failed` with the controller's reason). A late `granted` report turns a stored `controller_timeout` into `granted`; other late reports only set `reported_by_device`.
- A retry with the same `eventId` sends nothing: while the first request still waits, it joins that wait and gets the same reply; afterwards it returns the stored outcome.

### 4.2 BLE open (works without internet)

```mermaid
sequenceDiagram
    participant App
    participant API
    participant ESP as ESP32
    participant Act as ESP-01

    Note over App,API: While the phone has internet (login / background sync)
    App->>API: GET /app/sync
    API-->>App: memberships (schedule, combined restrictions, contract time zone),<br/>controllers {id, name, bleName, secret, gateIds}
    App->>App: store in secure local storage, record lastSyncAt

    Note over App,ESP: At the gate (no internet needed)
    App->>App: lastSyncAt within 7 days?
    App->>App: evaluate access rules (role, schedule, restrictions)
    App->>ESP: BLE connect to the gate's controller
    ESP-->>App: nonce (random, single-use)
    App->>ESP: {gateId, membershipId, deviceIdentifier, direction, occurredAt, eventId,<br/>HMAC-SHA256(secret, nonce ‖ all fields)}
    ESP->>ESP: check HMAC
    ESP->>Act: if valid, challenge–response over the local network (ADR-0006)
    Act->>Act: HMAC valid + from controller IP → relay
    Act-->>ESP: opened, or refused
    ESP-->>App: signed Result (opened, rejected, or the actuator failed,<br/>bound to the nonce and command, ADR-0011)
    App->>App: check the Result's tag, then disconnect
    App->>App: store event {eventId, gateId, direction, occurredAt} in local queue
    opt online controller, when connected to the broker
        ESP->>API: backup report on events/access over MQTT (see 6)
    end

    Note over App,API: Later, when the phone is back online
    App->>API: POST /app/events/batch [events]
    API->>API: INSERT ... ON CONFLICT (id) → stored once
```

- **Restrictions arrive already combined** (contract, unit and member levels): the rule lives only in the backend, so remote and BLE opens can't disagree. The app only evaluates the **schedule**, which depends on the time of the open. Controller secrets are only sent for buildings where the user has a membership that isn't suspended.
- **The app makes the decision and says which gate to open**; the ESP32 only checks that the app knows its secret, through a challenge–response that never sends the secret over BLE. The `gateId` is part of the HMAC, so a captured answer can't be altered to open a different gate. Details and accepted risks: [ADR-0004](adr/0004-ble-challenge-response.md); the wire format (GATT UUIDs, framing, key encoding, the controller's answers, timeouts): [ADR-0011](adr/0011-ble-opening-protocol.md).
- **Sync window:** if the app hasn't synced for more than **7 days**, it refuses BLE opens until it syncs again. This is how removals and suspensions reach users who stop connecting.
- **Entry or exit:** the person chooses *Enter* or *Leave* in the app before opening. The app sends that `direction` to the controller with the open request (covered by the HMAC, so it can't be altered on the way) and in its own event report; the controller forwards it in its report too. The gate opens the same way in both directions: the direction is only recorded. Both reports carry the same value; the first one stored wins.
- **Access log:** BLE opens are reported by the app. `online` devices also report them via MQTT, as a backup: the app's report wins whenever it arrives, and the shared `eventId` avoids duplicates ([ADR-0003](adr/0003-client-generated-event-ids.md)). The app queues every attempt (granted, denied by its own checks, failed) on the phone and uploads it when it can; an attempt stays queued until the API answers `stored`, `duplicate` or `rejected`.

### 4.3 Administration (CMS)

- An admin adds a member to a unit, sets the role and, for secondary/employee, the schedule (`always` or weekly rules).
- The member automatically gets access to all gates and services of the contract; the admin can **restrict** gates and services at contract, unit or member level (see 3.1).
- Suspending, restricting or editing a membership takes effect **immediately** for remote opens, and for BLE opens at the member's next app sync (at most 7 days, see 4.2).
- Admins can **regenerate a device secret** (e.g. after a security incident). The controller gets it, like its actuator list, from a new NVS image ([ADR-0012](adr/0012-firmware-stack-and-provisioning.md)), for both connectivity modes; pushing it over MQTT (`cmd/config`, see 6) is planned, not implemented.
- To provision or replace a controller's board without changing its secret, a super admin reads its **provisioning data** (current secret and gates) in the CMS, confirming their password; every read is audited ([ADR-0013](adr/0013-provisioning-data-without-rotating.md)).
- Each contract has one or more **device networks** (SSID, encrypted password, netmask, gateway); every controller and actuator is anchored to one, links only join devices on the same network, and provisioning data (controller and actuator) carries the network and the pair keys, under the same controls ([ADR-0014](adr/0014-actuator-http-api-and-local-provisioning.md)).
- Every change is written to an **audit log** (who changed what, when).

### 4.4 Self-management by primary members (app)

Primary members manage the **secondary members and employees of their own unit** from the app:

| Action | Primary can do it? |
|---|---|
| Create a secondary member or employee in their unit | ✅ (subject to the unit limits, see 3.2) |
| Edit role (secondary ↔ employee) and schedule | ✅ |
| Suspend and reactivate a secondary member or employee | ✅ (not a suspension set by an admin) |
| Edit a member's name | ❌ (CMS only: the name belongs to the user, shared across units) |
| Add or remove gate and service restrictions **for a secondary member or employee** | ✅ (membership level only; only gates of their contract) |
| Add restrictions at **unit** or **contract** level | ❌ (CMS only) |
| Delete (remove from the unit) | ✅ |
| See the unit's access log (every member's attempts, theirs included) | ✅ (only their own unit; same filters as the CMS log) |
| Manage members of **other** units | ❌ |
| Create, edit or delete **other primary** members | ❌ (CMS only) |
| Lift a restriction or suspension set by an **admin** | ❌ (see below) |

Rules:
- Authorisation is checked in the API on every request: the actor must hold an **active primary membership in the same unit** as the target membership.
- **Adding a member starts with the phone number** (CMS and app). If an account already has it (e.g. an employee who works in another unit), its name is shown and the new membership is linked to that user as is; otherwise a name is asked for and the user is created. The app shows only a **partial name** ("María G.") and allows 20 lookups per hour per user, so it can't be used to find out who owns a phone number.
- No invitation is sent for now: the person is told to install the app and log in with their number (SMS/email invitations need a paid provider).
- A primary member who is **suspended** can't manage the unit.
- **Delete** is a soft delete (`deleted_at`): the person loses access immediately but their access history is preserved.
- Restrictions and suspensions record **who created them** (admin or member). A primary member cannot remove a restriction or suspension created by an admin, so admins keep the final say.
- Changes made from the app go to the same audit log as CMS changes, with the primary's **membership** as the actor (it tells in which unit and with which role they acted).

### 4.5 The app's opening flow

The app has two tabs, *Inicio* (active contract, *My unit* for primaries, profile) and *Abrir*; details in [mobile/README.md](../mobile/README.md#how-the-app-is-organised).

- The person chooses **Bluetooth or internet** (a switch on the *Abrir* tab, kept on the phone) and then **Enter or Leave**. That `direction` is recorded with the event (see 4.2); it doesn't change which gates are offered.
- **Bluetooth:** the app scans for controllers by their `bleName` and offers only the gates of the controllers it detects (`gateIds` from `/app/sync`), from any of the person's contracts, crossed with what the person may use. If no controller is detected, no gate is offered.
- **Internet:** the app offers the gates of the **active contract**, chosen by the person among their memberships (kept on the phone).
- Primary members read their unit's access log in the app (`GET /app/contracts/{contractId}/units/{unitId}/events`), with the same filters as the CMS log.

### 4.6 App login (one device per user)

App users log in with **only their phone number**. The account is bound to **one phone**: the app sends a device identifier with every login and sync. Decision and trade-offs: [ADR-0007](adr/0007-device-bound-app-login.md).

| Situation | Result |
|---|---|
| Number has no active device (first login, or device released) | This device is bound; login succeeds |
| Number is bound to **this** device | Login succeeds |
| Number is bound to **another** device | `409 DEVICE_MISMATCH`: *"This number is already registered on another device"* |

- **Device identifier:** `ANDROID_ID` on Android (survives reinstalls); on iOS an app-generated UUID stored in the **Keychain** (survives reinstalls). IMEI is not available to apps on either platform.
- **Changing phone:** only a CMS user (`super_admin` or `staff`) can **release** the current device. After that, the next login binds the new phone.
- **Every sync** sends the device identifier; if it no longer matches the active device, the app logs out and wipes its local data (including controller secrets).
- Controller secrets for BLE opening are only sent to the bound device.

### 4.7 CMS login

CMS users (`super_admin`, `staff`) and technicians (`technician`, who only use the board programmer) log in with **email + password**; the CMS has no sign-up, the first super admin is created from the command line.

- Passwords hashed with **Argon2id**. Unknown emails, wrong passwords and deleted accounts return the same error, and an unknown email still runs a dummy hash, so responses don't reveal which emails exist.
- **Access token:** short-lived JWT (15 min, audience `bluty-cms`, its own secret). **Refresh token:** opaque `<id>.<secret>`, only a SHA-256 hash stored, **rotated on every use**. Presenting an already rotated token is treated as theft and revokes all of that user's sessions, except within **10 seconds** of its rotation: then two requests of the same browser raced to renew (e.g. a page and a prefetch), so the loser gets `REFRESH_TOKEN_JUST_ROTATED`, nothing is revoked, and the CMS reloads the page with the cookies the winner set. App refresh tokens rotate the same way, with two differences: within the 10 seconds the app gets the generic invalid-token error (still revoking nothing), and a reuse after them revokes only that device's sessions (app tokens are bound to the phone, see 4.6). A token ended any other way (logout, password change, account deletion) is just refused, so a browser still holding one can't end the sessions started since.
- Login, refresh and password changes have two rate limits: **5/minute per account** (login per email, refresh per session, password change per user), so one person's mistakes don't block others; and **20/minute per browser IP**, so trying one password on many accounts is still stopped. The CMS calls the API from its own server (BFF), so it forwards the browser's IP in `X-Client-IP`, which the API believes only next to a secret shared with the CMS (`CMS_PROXY_SECRET`); a client calling the API directly can't make one up. The CMS reads that IP from the entries its own trusted proxies add to `X-Forwarded-For` (`TRUSTED_PROXY_HOPS`), never from what the browser sends.
- Creating or deleting CMS users, and resetting another user's password (e.g. when they forgot it; `PUT /cms/users/{id}/password`, not for your own account), is restricted to `super_admin` and written to the audit log. Deleting a user or resetting their password revokes all their sessions. Every CMS user changes their own password on the CMS's account page, confirming the current one (`POST /cms/users/me/password`); the CMS users page lists the accounts, and only `super_admin` sees the actions on them.

### 4.8 Device health
- Controllers publish a **heartbeat** every 60 s and use an MQTT **Last Will** message to report unexpected disconnection. A controller should send its first heartbeat as soon as it connects: after a reconnect, the broker may deliver the old connection's Last Will first.
- The backend stores each online controller's status, last heartbeat time (as received), firmware version and Wi-Fi signal (RSSI). It marks a controller offline on its Last Will, or after 3 missed heartbeats (a sweep every 60 s), and ignores reports from `ble_only` controllers or unknown ids. The CMS API returns them with each controller, and the CMS's controllers table shows the status (or when it was last seen), the firmware version and, while online, the Wi-Fi signal; showing them per gate is pending.
- An `online` controller doesn't connect to the broker until **SNTP** has set its clock (three servers, `pool.ntp.org`, `time.google.com` and `time.cloudflare.com`, tried in turn), because `cmd/open` expires by the wall clock (`expiresAt`, see 6). Until then it works over BLE only, keeping its BLE reports for later, and the backend sees it as offline.

## 5. Data model (initial)

```mermaid
erDiagram
    CONTRACT ||--o{ UNIT : contains
    CONTRACT ||--o{ GATE : has
    CONTRACT ||--o{ CONTROLLER : has
    CONTRACT ||--o{ ACTUATOR : has
    CONTRACT ||--o{ DEVICE_NETWORK : has
    DEVICE_NETWORK |o--o{ CONTROLLER : "joined by"
    DEVICE_NETWORK |o--o{ ACTUATOR : "joined by"
    GATE ||--o| ACTUATOR : "opened by"
    CONTROLLER ||--o{ CONTROLLER_ACTUATOR : drives
    ACTUATOR ||--o{ CONTROLLER_ACTUATOR : "driven by"
    UNIT ||--o{ MEMBERSHIP : has
    USER ||--o{ MEMBERSHIP : holds
    USER ||--o{ USER_DEVICE : "logs in from"
    USER_DEVICE }o--o| CMS_USER : "released by"
    USER_DEVICE ||--o{ APP_REFRESH_TOKEN : "sessions"
    CMS_USER ||--o{ CMS_REFRESH_TOKEN : "sessions"
    MEMBERSHIP ||--o{ SCHEDULE_RULE : "restricted by"
    CONTRACT ||--o{ GATE_RESTRICTION : "scope"
    UNIT ||--o{ GATE_RESTRICTION : "scope"
    MEMBERSHIP ||--o{ GATE_RESTRICTION : "scope"
    GATE ||--o{ GATE_RESTRICTION : "denied gate"
    CONTRACT ||--o{ SERVICE_RESTRICTION : "scope"
    UNIT ||--o{ SERVICE_RESTRICTION : "scope"
    MEMBERSHIP ||--o{ SERVICE_RESTRICTION : "scope"
    GATE ||--o{ ACCESS_EVENT : records
    MEMBERSHIP ||--o{ ACCESS_EVENT : performs
    CMS_USER ||--o{ AUDIT_LOG : "writes (actor)"
    MEMBERSHIP ||--o{ AUDIT_LOG : "writes (actor)"

    CONTRACT {
        uuid id PK
        string name
        string address "nullable"
        string timezone "IANA, e.g. Europe/Dublin"
        smallint max_primary_per_unit
        smallint max_secondary_per_unit
        smallint max_employee_per_unit
        timestamptz created_at
        timestamptz deleted_at "nullable, soft delete"
    }
    UNIT {
        uuid id PK
        uuid contract_id FK
        string label "e.g. Apt 4B"
        timestamptz deleted_at "nullable, soft delete"
    }
    GATE {
        uuid id PK
        uuid contract_id FK
        string name
        enum type "vehicle | pedestrian"
        timestamptz deleted_at "nullable, soft delete"
    }
    DEVICE_NETWORK {
        uuid id PK
        uuid contract_id FK
        string name "unique per contract"
        string ssid
        string password_encrypted "WPA2 passphrase"
        inet netmask
        inet gateway
    }
    CONTROLLER {
        uuid id PK
        uuid contract_id FK
        uuid network_id FK "nullable, same contract"
        string name "unique per contract"
        string description "nullable"
        inet ip_address "static, unique per contract"
        string firmware_version "nullable"
        string ble_name "unique"
        enum connectivity "online (BLE + internet) | ble_only"
        string secret_encrypted "BLE HMAC key with the app"
        string thing_name "nullable, online only"
        enum status "online | offline"
        timestamptz last_seen_at "nullable"
        int rssi "nullable, Wi-Fi dBm, last heartbeat"
    }
    ACTUATOR {
        uuid id PK
        uuid contract_id FK "always the gate's"
        uuid gate_id FK "unique: one actuator per gate"
        uuid network_id FK "nullable, same contract"
        inet ip_address "static"
        string firmware_version "nullable"
    }
    CONTROLLER_ACTUATOR {
        uuid controller_id PK,FK
        uuid actuator_id PK,FK
        string local_key_encrypted "HMAC key for this pair"
    }
    USER {
        uuid id PK
        string full_name
        string phone "login, E.164, unique"
        string email "nullable"
    }
    USER_DEVICE {
        uuid id PK
        uuid user_id FK
        string device_identifier "ANDROID_ID / Keychain UUID"
        string device_name "nullable"
        enum platform "ios | android"
        timestamptz bound_at
        timestamptz last_sync_at "nullable"
        timestamptz released_at "nullable"
        uuid released_by_id FK "nullable, cms_user"
    }
    APP_REFRESH_TOKEN {
        uuid id PK
        uuid user_device_id FK
        string token_hash "SHA-256 of the secret"
        timestamptz expires_at
        timestamptz created_at
        timestamptz revoked_at "nullable"
        uuid replaced_by_id "nullable"
    }
    MEMBERSHIP {
        uuid id PK
        uuid unit_id FK
        uuid user_id FK
        string role "primary | secondary | employee"
        enum schedule_mode "always | scheduled, default always (ignored for primary)"
        timestamptz suspended_at "nullable"
        string suspended_by_type "cms_user | member, nullable"
        uuid suspended_by_id "nullable"
        timestamptz valid_from "nullable"
        timestamptz valid_until "nullable"
        string created_by_type "cms_user | member"
        uuid created_by_id
        timestamptz deleted_at "nullable, soft delete"
    }
    SCHEDULE_RULE {
        uuid id PK
        uuid membership_id FK
        enum day_of_week "monday .. sunday"
        smallint start_minute "0..1439"
        smallint end_minute "1..1440"
    }
    GATE_RESTRICTION {
        uuid id PK
        uuid contract_id FK "nullable, scope"
        uuid unit_id FK "nullable, scope"
        uuid membership_id FK "nullable, scope"
        uuid gate_id FK
        string created_by_type "cms_user | member"
        uuid created_by_id
        timestamptz created_at
    }
    SERVICE_RESTRICTION {
        uuid id PK
        uuid contract_id FK "nullable, scope"
        uuid unit_id FK "nullable, scope"
        uuid membership_id FK "nullable, scope"
        enum service "remote_open | ble_open"
        string created_by_type "cms_user | member"
        uuid created_by_id
        timestamptz created_at
    }
    ACCESS_EVENT {
        uuid id PK "generated at origin"
        uuid gate_id FK
        uuid membership_id FK "required"
        string channel "remote | ble"
        string direction "entry | exit, chosen in the app; null on older events"
        string result "granted | denied | failed"
        string reason "nullable, e.g. outside_schedule"
        timestamptz occurred_at "BLE: phone clock, remote: server clock at the request"
        timestamptz received_at "server clock"
        boolean reported_by_app
        boolean reported_by_device
        string user_full_name "snapshot"
        string user_phone "snapshot"
        string device_identifier "phone that opened"
        string unit_label "snapshot"
        string contract_name "snapshot"
        boolean snapshot_from_app
        string gate_name "snapshot"
    }
    CMS_USER {
        uuid id PK
        string email "unique"
        string full_name
        string role "super_admin | staff | technician"
        timestamptz deleted_at "nullable, soft delete"
    }
    CMS_REFRESH_TOKEN {
        uuid id PK
        uuid cms_user_id FK
        string token_hash "SHA-256 of the secret"
        timestamptz expires_at
        timestamptz created_at
        timestamptz revoked_at "nullable"
        uuid replaced_by_id "nullable"
    }
    AUDIT_LOG {
        uuid id PK
        string actor_type "cms_user | member"
        uuid actor_id
        string action
        string entity_type
        uuid entity_id
        jsonb before "nullable"
        jsonb after "nullable"
        timestamptz created_at
    }
```

Notes:
- **Membership** links a user to a unit. The same person can belong to several units (e.g. an employee working in two apartments), each with its own role and schedule.
- Constraints: `end_minute > start_minute` on schedule rules; `schedule_mode` is never null (default `always`); `scheduled` mode requires at least one rule.
- Days are stored as a named enum (`monday` … `sunday`) rather than numbers, to avoid the classic "is 0 Sunday or Monday?" ambiguity between languages.
- **Gate and service restrictions** are deny lists: no rows = everything allowed. Each row has **exactly one** scope column set (`contract_id`, `unit_id` or `membership_id`), enforced by a `CHECK (num_nonnulls(contract_id, unit_id, membership_id) = 1)` constraint. Nullable foreign keys keep referential integrity without one table per level.
- Uniqueness per scope (`contract_id + gate_id`, `unit_id + gate_id`, …) prevents duplicates; PostgreSQL treats NULLs as distinct, so each unique index only applies to its own scope.
- The restricted gate must belong to the same contract as the scope (validated in the API).
- Membership-level restrictions are per **membership**, so a person who belongs to two units can be restricted in one and not in the other.
- `created_by_type` / `suspended_by_type` record whether a CMS user (`cms_user`) or a primary member (`member`) made the change; the API uses it to stop members from undoing admin decisions.
- Memberships are soft-deleted (`deleted_at`) so access history keeps pointing to a valid row.
- **Contracts, units and gates** are soft-deleted too. Unit labels and gate names are unique **among active rows** of a contract (partial unique indexes), so a deleted name can be reused. Deleting a contract doesn't touch its units and gates: every operation on them checks the contract is active, which keeps the `units → contracts` and `gates → contracts` modules free of a dependency cycle.
- New contracts default to **2 primary, 2 secondary and 2 employee** members per unit.
- `access_event.id` is generated at the origin (app or device), never by the database — see [ADR-0003](adr/0003-client-generated-event-ids.md).
- `occurred_at` and `received_at` are kept separately because offline events arrive late and phone clocks drift. For BLE opens `occurred_at` is the **phone's** clock: the app puts it in the signed command and the controller only passes it along in its report. For remote opens it is the **server's** time when the request arrived.
- Columns that can be null are marked `nullable`; the rest are `NOT NULL`. Columns listing their values (`a | b`), typed `enum` or `string` above, are all Prisma enums. Refresh tokens (`app_refresh_token`, bound to the phone, and `cms_refresh_token`) store only a hash; see 4.7.
- Every access event belongs to a membership (no membership means no access to device data). Events store a **snapshot** of the user's name and phone, the unit, the contract and the gate name **as the app showed them** at the time; if the controller reports first, the backend fills them provisionally and the app's values replace them later ([ADR-0003](adr/0003-client-generated-event-ids.md)). The app includes `membershipId`, `deviceIdentifier`, `direction` and `occurredAt` in the BLE request (covered by the HMAC); the controller forwards them, and the backend matches them against the membership and the user's devices, so the log is complete even when the controller reports before the app. The log stays accurate even if those change or the membership is deleted later; the foreign keys are still used for filtering and joins.
- **Controllers and actuators are separate tables** ([ADR-0006](adr/0006-controller-and-actuator-devices.md)): every column is `NOT NULL` where it must be, and foreign keys guarantee an actuator is only linked to controllers.
- **`controller_actuator`** is a many-to-many link: a controller can drive several gates and a gate can be opened from several controllers. Each pair has its own **local key**, so one controller can be removed or re-keyed without touching the others.
- The actuator stores its contract, and a composite foreign key `(gate_id, contract_id)` keeps it equal to its gate's. Each device's `network_id` is likewise a composite foreign key with `contract_id`, so its network is always its own contract's ([ADR-0014](adr/0014-actuator-http-api-and-local-provisioning.md)). The API validates that linked controllers belong to the same contract and network.
- `ip_address` uses PostgreSQL's `inet` type, so invalid addresses are rejected. Uniqueness across both tables within a site is validated in the API.
- Controller secrets and local keys are **encrypted** (not hashed) in the database: the backend must send controller secrets to authorised apps, and each controller its actuators' IPs and keys (and each actuator its controllers' IPs and keys, at installation).
- **CMS users** (`cms_user`) are a separate entity from app users (`app_user`): different login, different permissions. App and CMS tokens use different JWT audiences and signing keys, so an app token can't call CMS endpoints.
- CMS roles: **`super_admin`** (owner of the platform), **`staff`** (people who operate the CMS day to day) and **`technician`** (people who install the boards). The first two have full access to every contract and feature, **except**:
  - **managing CMS accounts**: only `super_admin` can create or delete CMS accounts and reset another account's password;
  - **devices** (controllers, actuators, their links, secrets and keys): only `super_admin`, reads included. A mistaken change there stops gates from opening, and staff work on operations, not installations.

  A **technician** has no access to the CMS: its login refuses them. They sign in to the board programmer ([`firmware/programmer`](../firmware/programmer/README.md)) and the API only lets them list contracts, gates, networks (without passwords), controllers, their links and actuators, and read a board's provisioning data with their own password, audited like a super admin's.

  Permissions are checked through a single guard. A route that names no roles is for `super_admin` and `staff`, so a new one stays closed to technicians until it says otherwise.

## 6. MQTT topics

| Topic | Direction | Purpose | QoS |
|---|---|---|---|
| `bluty/{deviceId}/cmd/open` | backend → controller | Open command `{"eventId", "gateId", "direction": "entry" \| "exit", "expiresAt"}`, `expiresAt` in epoch milliseconds (now + 15 s): ignored after it (ADR-0015) | 1 |
| `bluty/{deviceId}/cmd/config` | backend → controller | **Planned, not implemented:** secret regeneration; actuator list (`gateId`, IP, local key). Only its name exists in the backend; nothing publishes it and the firmware subscribes only to `cmd/open` | 1 |
| `bluty/{deviceId}/events/access` | device → backend | Access events. BLE opens: `{"eventId", "gateId", "membershipId", "deviceIdentifier", "direction", "occurredAt", "result": "granted" \| "failed", "reason": null \| "actuator_unreachable" \| "actuator_rejected"}`, the fields of the app's signed BLE command (ADR-0011) plus what happened at the gate; the app's report of the same event wins (ADR-0003). Remote opens: `{"eventId", "channel": "remote", "gateId", "result": "granted" \| "failed", "reason": null \| "actuator_unreachable" \| "actuator_rejected"}`, the controller's answer to a `cmd/open` (ADR-0015) | 1 |
| `bluty/{deviceId}/status` | device → backend | Heartbeat every 60 s `{"online": true, "firmware": "1.2.0", "rssi": -61}` (`firmware` up to 32 printable characters and `rssi` an integer from -127 to 0, both optional); Last Will `{"online": false}` | 1 |

The `online` controller's firmware publishes and reads these ([firmware/README.md](../firmware/README.md)). For demos and end-to-end tests without the boards, a simulated controller (`npm run device:simulate`, [backend/README.md](../backend/README.md#simulated-controller)) publishes the same heartbeats, Last Will, BLE reports and remote answers with its own certificate.

Each controller may only publish/subscribe under its own `{deviceId}` (enforced by broker ACLs / IoT Core policies). `{deviceId}` is the controller id, which is also the CN of its client certificate; locally the broker is Mosquitto with mutual TLS ([docker/mosquitto/README.md](../docker/mosquitto/README.md)). MQTT applies to `online` controllers only; actuators never talk to the internet. Every controller, `online` or `ble_only`, gets its secret, Wi-Fi settings and actuator list from its NVS image ([ADR-0012](adr/0012-firmware-stack-and-provisioning.md)); an `online` controller's image also carries its MQTT settings: the broker URL, the CA, and its client certificate and key (`firmware/controller/tools/provision.py`; they never come from the CMS). A rotated secret, a changed actuator list or a new certificate means building and flashing a new image.

Sessions: the backend keeps a persistent session (24 h expiry), so reports published while it was disconnected reach it when it reconnects; the firmware uses esp-mqtt's default clean session, so a controller gets no commands queued while it was offline. That is intended: `cmd/open` expires after 15 s anyway (ADR-0015).

Offline backlog: an `online` controller's BLE backup reports go through a backlog in RAM that keeps the **newest 32** not yet acknowledged (a full backlog overwrites the oldest), also while it is disconnected or waiting for SNTP (see 4.8). It sends them **oldest first, one at a time**, and drops each only on its PUBACK; one waiting when the connection drops goes again on the next connection (the backend ignores a duplicate by `eventId`). The backlog is lost on reboot; the app's own report still logs those opens. Answers to `cmd/open` aren't kept: one produced while the controller is disconnected is dropped, and the backend's stored `controller_timeout` stands (see 4.1).

## 7. Security overview

| Concern | Measure |
|---|---|
| App authentication | Phone number + bound device identifier; one active device per user, released only from the CMS (ADR-0007); JWT access + refresh tokens tied to the device |
| CMS authentication | Email + password (Argon2id); 15-min JWT with its own audience and secret; rotating refresh tokens with reuse detection; rate-limited login (see 4.7) |
| Authorisation | Membership, role, schedule and restrictions checked by the backend (remote opens) and by the app (BLE opens) |
| Member self-management | Primary members can only act on secondary/employee memberships of their own unit; ownership checked in the API on every request (protects against IDOR) |
| CMS permissions | CMS roles `super_admin` and `staff`; same access to operations, but only `super_admin` can create or delete CMS accounts, reset their passwords and manage devices. A `technician` can't use the CMS, only read what the board programmer needs; enforced by a single permission guard |
| Device identity | Unique X.509 certificate per `online` device, mutual TLS to the broker |
| BLE opening | Challenge–response (HMAC-SHA256 over a single-use device nonce) with a per-device secret that never travels over BLE; secret kept in platform secure storage (Keychain / Keystore); app refuses to open after 7 days without sync. Accepted risks in [ADR-0004](adr/0004-ble-challenge-response.md) |
| Local network | Controller → actuator HMAC challenge–response (local key never sent) + source IP filter; devices on a dedicated Wi-Fi network separate from residents |
| Secrets at rest | Controller secrets and controller–actuator keys encrypted in the database |
| Command replay (MQTT) | `expiresAt` on commands (15 s); the backend never sends `cmd/open` twice for one `eventId`, and the controller remembers the last 8 it acted on until they expire: a QoS 1 redelivery doesn't open the gate again (it's ignored while opening, and answered again with the same outcome after). Only more than 8 opens within one 15 s window would push one out |
| Least privilege | Per-device topic ACLs |
| Accountability | Audit log for every change, from the CMS or the app |

## 8. Evolution

1. **Cloud:** move from local Mosquitto to AWS IoT Core; deploy API on AWS (ECS) with RDS.
2. **Telemetry service (Python):** consumes device status and events for analytics and anomaly detection.
3. **AI assistant:** natural-language queries over access events using LLM tool calling against the API (e.g. "Who entered through the main gate last night?").
4. **Observability:** structured logs with correlation IDs (`eventId`), Prometheus metrics, Grafana dashboards.

## 9. Open questions

- Can a primary member lift a restriction or suspension set by an **admin**? Current model: no, admins have the final say.
- Should suspended members count towards the limit? Current model: yes (they still hold a slot and can be reactivated).
- ~~Should a remote open wait synchronously for the device ack, or return `202 Accepted` and push the result?~~ Decided: a sync wait of up to 15 s ([ADR-0015](adr/0015-remote-opening.md)).
- Should the 7-day sync window be configurable per contract?
