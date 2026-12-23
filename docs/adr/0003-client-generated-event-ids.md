# ADR-0003: Generate access event IDs at the origin and ingest idempotently

- **Status:** Accepted
- **Date:** 2026-10-07

## Context

The same access event can reach the backend more than once:

1. **Dual reporting:** during a BLE open on an `online` device, both the app and the device report the event (the app possibly hours later, when the phone is back online).
2. **Retries:** HTTP retries from the app (including re-uploads of its offline queue) and MQTT QoS 1 redelivery.

If the database generated IDs, each copy would become a separate row and the audit log would be wrong.

## Decision

- The **originator** of an access attempt generates a UUID v4 `eventId`:
  - Remote open: the app generates it and sends it to the API, which forwards it in the MQTT command.
  - BLE open: the app generates it and sends it to the device in the BLE request; it is included in the challenge–response HMAC (see ADR-0004).
- Every report of that event (app, device, retries) carries the same `eventId`.
- Two ingestion paths: the **controller** reports over MQTT with IDs only; the **app** reports over HTTP (`POST /app/events/batch`) with IDs **plus a snapshot** of the names it showed the user (user name and phone, unit, contract, gate).
- Ingestion uses `INSERT ... ON CONFLICT (id) DO UPDATE` with these merge rules. **The app's report always wins; the controller's is the backup** for when the app never reports (a broken phone, an uninstalled app) (update, 2026-11-01):
  - `reported_by_app` / `reported_by_device` flags are OR-ed.
  - **Controller first:** stored with the controller's `result` and `reason`; the backend matches the IDs against its data and fills the snapshot texts (`snapshot_from_app = false`).
  - **App report for an existing event:** it replaces the snapshot texts and sets `snapshot_from_app = true`. If only the controller had reported, it also replaces `result` and `reason`. Between two app reports, the first `result` stays.
  - **App first, controller later:** the controller's report only sets `reported_by_device`; nothing the app sent is overwritten.
  - **`occurred_at`** is never replaced: both reports carry the same phone timestamp (the controller forwards the value the app sent over BLE, covered by the HMAC). If they ever differ, the stored value is kept and the backend logs a warning, since it points to a bug or a modified app.
- A controller may only report gates it drives (the gate's actuator is linked to it), for members of the gate's contract, within the same time window as the app's reports. Anything else is logged and ignored. Unlike the app's, a late controller report for a gate whose actuator was unlinked or removed after the opening is ignored too: the app's report, if any, still records it.
- **Remote opens are recorded by the backend**, not by the app: it stores each attempt when the request arrives and updates it with the controller's reply; the controller's later report follows its own rules ([ADR-0015](0015-remote-opening.md)) (update, 2026-11-01). The BLE ingestion paths never touch a remote event: an app upload or a BLE controller report with its id, even for the same member and gate, is a conflict (`event_id_conflict`).
- The backend still validates that the `membershipId` belongs to the authenticated user and the `deviceIdentifier` is their bound device, so nobody can upload events on behalf of someone else.

## Consequences

- ✅ Exactly-once storage on top of at-least-once delivery.
- ✅ Ingestion endpoints and consumers are safe to retry.
- ✅ The `eventId` doubles as a correlation ID across app, API, broker and device logs.
- ❌ The backend must validate that the event's `gateId`/`userId` match a plausible attempt, so a client can't forge events with arbitrary IDs.
- ❌ The snapshot texts are client-provided: a modified app could send altered names. Accepted, since the IDs are validated and the texts only affect how the log is displayed.
- ❌ When the app reports, the log shows what the phone saw, even if the controller knows better: an opening whose answer never reached the phone is logged `timeout`. (Until 2026-12-23 an actuator that didn't answer was also logged `granted`; the controller now answers the phone after the actuator, [ADR-0011](0011-ble-opening-protocol.md).) The controller's report only marks that it reported too. Accepted (the user's decision): the app's view is the record, the controller's is the backup.
