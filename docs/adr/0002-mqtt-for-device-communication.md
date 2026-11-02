# ADR-0002: Use MQTT for backend ↔ device communication

- **Status:** Accepted
- **Date:** 2026-10-07
- **Updated:** 2026-11-02 (only the backend keeps a persistent session; controllers use a clean session; the local broker also authenticates with certificates)

## Context

Gate controllers (ESP32) sit behind NAT on unreliable Wi-Fi networks. The backend must push commands (open, config) to them with low latency, and devices must report events and status. Options considered:

| Option | Pros | Cons |
|---|---|---|
| HTTP polling from device | Simple | High latency or high traffic; wasteful on constrained devices |
| WebSockets | Bidirectional, low latency | Reconnection, delivery guarantees and auth must be built by hand |
| **MQTT** | Designed for constrained devices; QoS levels; persistent sessions; Last Will; native support in AWS IoT Core and ESP-IDF | Requires a broker; another protocol to operate |

## Decision

Use MQTT over TLS with QoS 1 for commands and events, persistent sessions, and Last Will messages for disconnect detection. Run **Mosquitto** locally (Docker Compose) and **AWS IoT Core** in the cloud.

## Consequences

- ✅ Devices only make outbound connections, so NAT is not a problem.
- ✅ Commands queued by the broker are delivered when a device reconnects (persistent session).
  - **Update, 2026-11-02:** as built, only the backend keeps a persistent session (24 h expiry), so device reports published while it was disconnected reach it on reconnect. The controller's firmware uses esp-mqtt's default clean session: commands sent while it was offline are not kept for it, which is fine because `cmd/open` expires after 15 s ([ADR-0015](0015-remote-opening.md)) and there is no other command yet.
- ❌ QoS 1 means **at-least-once** delivery: duplicates are possible. Consumers must be idempotent (see [ADR-0003](0003-client-generated-event-ids.md)), and commands carry an expiry so a late delivery never opens a gate.
- ❌ The local broker and AWS IoT Core differ in auth (username/ACLs vs X.509 + policies); the device code must support certificate-based auth from the start to avoid surprises.
  - **Update, 2026-11-02:** as built, the local Mosquitto broker already uses mutual TLS: it requires a client certificate and takes its CN as the username (`require_certificate`, `use_identity_as_username` in `docker/mosquitto/mosquitto.conf`), and an ACL file (`docker/mosquitto/acl`) limits each client's topics. The backend and the controllers connect with a CA, a certificate and a key. Only the policy mechanism differs from AWS IoT Core: an ACL file instead of IoT policies.
