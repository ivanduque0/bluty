# ADR-0006: Controllers (ESP32) and actuators (ESP-01), many-to-many

- **Status:** Accepted
- **Date:** 2026-10-07
- **Updated:** 2026-11-02 (every controller gets its actuator list from its NVS image; `cmd/config` is not implemented; static IPs come from the NVS image)

## Context

A site usually has several gates (vehicle gate, pedestrian door) that may be far from each other but share the same local Wi-Fi network. Each gate needs a relay. Putting a full ESP32 (BLE + MQTT + crypto) on every gate is more expensive and means more devices to provision, secure and update.

## Decision

- **Controller (ESP32):** receives commands from the app (BLE challenge–response, [ADR-0004](0004-ble-challenge-response.md)) and, for `online` sites, from the backend (MQTT, [ADR-0002](0002-mqtt-for-device-communication.md)). It knows its actuators (`gateId`, IP, local key) and forwards each command to the right one over the **local network**.
- **Many-to-many:** one controller can drive several gates, and one gate can be opened from several controllers placed in different spots (e.g. one at each end of a driveway).
- **Actuator (ESP-01 + relay):** one per gate. Opens its relay only when one of its controllers proves it knows the **local key of that controller–actuator pair**.
- **Static IPs** for both controllers and actuators, set in their firmware.
  - **Update, 2026-11-02:** as built, the IP, netmask and gateway come from each device's NVS image (`ip`, `netmask`, `gateway`, [ADR-0014](0014-actuator-http-api-and-local-provisioning.md)); every device of a kind runs the same binary ([ADR-0012](0012-firmware-stack-and-provisioning.md)).
- **Controller → actuator security**, same pattern as app → controller ([ADR-0004](0004-ble-challenge-response.md)):

```mermaid
sequenceDiagram
    participant ESP as ESP32 controller
    participant Act as ESP-01 actuator

    ESP->>Act: GET /nonce
    Act->>Act: generate random nonce (single-use, expires in a few seconds)
    Act-->>ESP: nonce
    ESP->>Act: POST /open {eventId, HMAC-SHA256(localKey, nonce ‖ eventId)}
    Act->>Act: request from one of its controllers' IPs? HMAC with that pair's key matches (constant-time)?
    Act->>Act: both yes → relay, then discard nonce
```

  - The local key never travels over the network; a captured request can't be replayed.
  - **One key per controller–actuator pair**, so a controller can be removed or re-keyed without touching the others.
  - The **source IP filter** (only its controllers' IPs) is a cheap extra layer, not the main protection: IPs are easy to spoof on a local network.
  - The ESP8266 core ships HMAC-SHA256 (BearSSL), so the actuator firmware stays small.
- **Installation guideline:** devices go on a **dedicated Wi-Fi network** (separate SSID and password, or a VLAN), isolated from the residents' network.
- **Data model: two tables plus a link table** (`controller`, `actuator`, `controller_actuator`). Options considered:

| Option | Pros | Cons |
|---|---|---|
| Single `device` table with a `type` column | One query to list all devices | Type-specific columns must be nullable and guarded with `CHECK`s; the database can't ensure `controller_id` points to a controller (needs a trigger); optional fields everywhere in the generated TypeScript types |
| **Separate `controller` and `actuator` tables** | `NOT NULL` where needed; foreign keys enforce that links only join controllers to actuators; exact TypeScript types; new device types add a table without touching others | A few shared columns repeated (`ip_address`, `firmware_version`); listing all devices needs two queries or a view |
| Base `device` table + one table per type (class table inheritance) | No repeated columns | Extra joins; only worth it with many types sharing many fields |
- The controller gets its actuator list on site (`ble_only`) or via `cmd/config` over MQTT (`online`).
  - **Update, 2026-11-02:** as built, every controller, `online` or `ble_only`, gets its secret and actuator list from its NVS image ([ADR-0012](0012-firmware-stack-and-provisioning.md), [ADR-0014](0014-actuator-http-api-and-local-provisioning.md)); a rotated secret or a changed actuator list means a new image. `cmd/config` is planned, not implemented: the backend only names the topic and the firmware subscribes only to `cmd/open`.

## Consequences

- ✅ Cheap actuators (ESP-01) per gate; only one device per site needs BLE, crypto and internet.
- ✅ The app connects to any controller in range and says which gate to open; several controllers can cover the same gate.
- ✅ Static IPs set in firmware don't depend on router configuration (no DHCP reservation needed). They are set in the NVS image, not in the firmware binary (update, 2026-11-02).
- ✅ One security pattern (challenge–response) on both hops: app → controller and controller → actuator.
- ✅ Redundancy is possible: a gate linked to two controllers keeps working if one fails.
- ❌ The actuator must store the IP and key of each of its controllers (a short list in its firmware or flash).
- ❌ Static IPs must be planned per site to avoid conflicts with other devices on the network (IPs are unique per contract in the database, but the router doesn't know about them).
- ❌ Two HTTP round trips per open on the local network (a few milliseconds).
- ❌ **Accepted risk:** traffic is plain HTTP, so someone on the devices' network can see *that* a gate was opened, but not the key. Mitigated by the dedicated Wi-Fi network.
