# ADR-0002: Use MQTT for backend ↔ device communication

- **Status:** Accepted
- **Date:** 2026-10-07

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
- ❌ QoS 1 means **at-least-once** delivery: duplicates are possible. Consumers must be idempotent (see [ADR-0003](0003-client-generated-event-ids.md)), and commands carry an expiry so a late delivery never opens a gate.
- ❌ The local broker and AWS IoT Core differ in auth (username/ACLs vs X.509 + policies); the device code must support certificate-based auth from the start to avoid surprises.
