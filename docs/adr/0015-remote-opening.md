# ADR-0015: Remote opening waits for the controller on the HTTP request

- **Status:** Accepted
- **Date:** 2026-11-01

## Context

A member with internet can open a gate without being next to it: the API checks the access rules and sends `cmd/open` to the gate's controller over MQTT ([ADR-0002](0002-mqtt-for-device-communication.md), [architecture, section 4.1](../architecture.md#41-remote-open-online)). The architecture left open whether the request waits for the controller's reply or returns `202 Accepted` and pushes the result later. Things to settle:

- How the app learns the outcome, and how long it waits.
- The reply arrives over MQTT at whichever API instance the broker delivers it to, which may not be the one holding the request.
- Who records the attempt in the access log ([ADR-0003](0003-client-generated-event-ids.md)): for BLE opens the app does; a remote open happens on the server.
- What happens when the controller answers after the request stopped waiting.
- Which controller gets the command when several drive the gate, and what to do when none is online.

## Decision

- **The request waits for the reply**: `POST /app/gates/{id}/open {eventId, membershipId, direction}` answers `{eventId, result, reason}` once the controller replies, or after **15 s** (the user's choice) with `failed · controller_timeout`. The command carries `expiresAt` = the same 15 s, in epoch milliseconds, so a message the broker delivers late never opens the gate after nobody waits for it. No WebSocket: holding a WebSocket open until the reply costs Node the same as a pending HTTP request (an open socket and a pending promise), and it adds an upgrade, its own authentication and gateway settings. No `202` + push either: push needs its own channel, for one answer that comes in seconds.
- **A feature module, not a microservice**: `remote-opening/` inside the API, with its own port for the wait (`PendingOpenings`). A separate service would need its own deployment, auth and database access for a few hundred lines.
- **The wait goes through Redis** (`PendingOpenings`: `waitFor(eventId, timeout)`, registered before publishing so a quick reply always finds it; `resolve(eventId, reply)`): every instance subscribes to one Redis channel, so the reply reaches the request on any instance. Without `REDIS_URL` it stays in memory, for a single instance.
- **The backend owns remote records**: every attempt is stored with channel `remote`, the server's time, the bound device's identifier and the backend's names (`snapshot_from_app = false`, `reported_by_app = true`). Denied by the access rules → `denied` with the rule's reason, at once. Before publishing, the attempt is stored as **`failed · controller_timeout`**, so a crash while waiting still leaves it in the log; the reply then sets `granted`, or `failed` with the controller's reason (`actuator_unreachable`, `actuator_rejected`). A retry with the same `eventId` sends no second command: while the first request still waits (the row is the provisional timeout and its 15 s haven't passed), the retry joins the same wait (`PendingOpenings` takes several waiters per opening) and gets the same reply, so a phone that lost its connection halfway still learns the outcome; if its wait ends without a reply, it answers what's stored by then (the reply may have reached the first request just before the retry joined), `controller_timeout` only if that's still the provisional value; afterwards it returns what's stored. A remote event's id is the backend's: the BLE ingestion (app uploads, controllers' BLE reports) never updates it, even for the same member and gate (`event_id_conflict`, [ADR-0003](0003-client-generated-event-ids.md)).
- **The controller reports on `events/access`** with `"channel": "remote"`: `{eventId, channel, gateId, result: "granted" | "failed", reason}`. It counts only for a gate driven by that controller and a remote event on that gate; it always sets `reported_by_device`.
- **Late reply:** a stored `failed · controller_timeout` becomes **`granted`** when the controller later reports `granted` (the user's decision: the gate did open, so the log believes the controller). Any other late report only sets `reported_by_device`.
- **Controller choice:** among the controllers linked to the gate's actuator with `connectivity = online` and `status = online`, the one whose last heartbeat is the latest. **None → `failed · controller_offline` at once**: waiting 15 s for a controller that can't hear the command helps nobody. The same when the API runs without the device link.

## Consequences

- ✅ The app gets the outcome in the same request, in seconds, without a push channel or a socket protocol.
- ✅ Works with several API instances; one Redis channel, no shared state besides it.
- ✅ The log always has the attempt, even if the API stops while waiting. It ends with the controller's answer when the waiting request receives it; otherwise only a controller's `granted` corrects it (a `failed` reason reaches the log only through the waiting request).
- ❌ A request can hold a connection for up to 15 s; proxies and load balancers must allow it.
- ❌ The app's answer can differ from the log: the request says `controller_timeout` while a late report turns the event into `granted`.
- ❌ With Redis down, a reply that reaches another instance is lost and that request times out; the log is corrected only if the reply was `granted`.
- While the API is disconnected from the broker, requests answer `controller_offline` at once instead of waiting out the timeout.
- ❌ A controller that drops without its Last Will stays `online` until it misses 3 heartbeats (a few minutes): commands still go to it and those requests time out.
