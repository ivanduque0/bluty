# ADR-0011: BLE opening protocol (app ↔ controller)

- **Status:** Accepted
- **Date:** 2026-10-20
- **Updated:** 2026-11-02 (an online controller's SNTP clock is not used by the BLE checks); 2026-12-23 (the controller answers after the actuator: `ok` means the gate opened)

## Context

[ADR-0004](0004-ble-challenge-response.md) decides how a phone opens a gate over Bluetooth: the controller hands out a nonce, the app answers with the opening request and an HMAC-SHA256 over the nonce and the request, keyed with the controller's secret. It leaves the wire format open: no GATT UUIDs, no serialization, no key encoding and no answer from the controller.

The app (stage 5) is built before the firmware (M4), so this ADR fixes the format both must follow. The firmware implements it as written; the app tests it against a fake controller.

## Decision

### Discovery

- **Advertising data:** flags + the 128-bit service UUID below (3 + 18 = 21 of the 31 bytes).
- **Scan response:** the complete local name, the controller's `bleName` (`BLUTY-` + 12 uppercase hex characters, `backend/src/devices/domain/controller-device.ts`; 20 bytes). It doesn't fit next to the UUID in the advertising data, and it must not be shortened: the app matches it exactly.
- The app scans actively for the service UUID, keeps only names it got from `/app/sync` (`controllers[].bleName`) and shows only the gates of those controllers the person may use (`mobile/README.md`, "Abrir").
- **One connection at a time:** while a phone is connected, the controller stops advertising; it drops the connection after answering, after 15 s without a valid exchange, or 12 s after accepting a command if its actuator's outcome never came. A phone that can't connect retries or reports `ble_connection_failed`.

### GATT service

| | UUID | Properties | Content |
|---|---|---|---|
| Service | `80860153-6110-432a-bf15-4e2019cf2445` | primary | Bluty opening |
| Nonce | `95e69254-139f-4cc4-aaf4-e79fedd0c7cb` | read | 16 random bytes (hardware RNG) |
| Command | `20895bf8-42be-424b-8380-abd9c5a354f8` | write (with response), up to 512 bytes | the opening request, below |
| Result | `8fb77f56-6ed4-48e6-be55-70015d1abab0` | notify | the controller's signed answer, below |

### Exchange

The app runs these steps in order:

1. **Before connecting**, if the person turned on fingerprint / Face ID, the app asks for it. It must come first: the nonce only lasts 10 s.
2. It connects and, on Android, asks for an MTU of 247 (iOS negotiates its own).
3. It subscribes to **Result**.
4. It reads **Nonce**. A read at offset 0 makes a new nonce for that connection; it replaces the previous one, is valid for **10 seconds** and can be used **once**. Reads at other offsets (a long read) return the rest of the same nonce.
5. It writes **Command**. The command is longer than one packet (about 270 bytes on Android, 290 on iOS; see below), so it always goes as a long write (Prepare / Execute Write). The controller must accept it up to 512 bytes. NimBLE assembles it; on Bluedroid the firmware handles the prepare writes itself.
6. The controller checks it and forgets the nonce, whatever the verdict. A rejected command gets its **Result** at once. For an accepted one, the controller first asks the gate's actuator to open ([ADR-0006](0006-controller-and-actuator-devices.md), [ADR-0014](0014-actuator-http-api-and-local-provisioning.md)) and notifies **Result** with what happened. Another command on the same connection meanwhile is ignored.
7. The app checks the Result's tag against that nonce and the command it wrote, and disconnects.

Once a command is received whole, the write itself always succeeds at the BLE level. Every verdict, good or bad, comes on **Result**. A rejection must never surface as a write error: the app would log it as `ble_connection_failed` instead of `controller_rejected`.

### Command

Bytes, in this order:

| Bytes | Content |
|---|---|
| 1 | Protocol version, `0x01` (`0x00` is reserved, see Result) |
| n | Body: a UTF-8 JSON object (any key order, no required spacing) |
| 32 | `HMAC-SHA256(key, nonce ‖ version ‖ body)` |

- **Key:** the controller secret decoded from base64url: 32 bytes. The API sends it **unpadded** (43 characters, no `=`), so add the padding before decoding (in Dart, `base64Url.decode(base64Url.normalize(secret))`; a plain `decode` rejects it). Never use the 43-character string itself as the key (`backend/src/devices/domain/device-key.ts`).
- The HMAC covers the **bytes as sent**. The controller computes it over the bytes it received; it never re-serializes the JSON. This is why the HMAC goes after the body instead of inside it: no canonical JSON is needed on either side.
- Body fields (all required; unknown fields are ignored, so new optional fields don't need a new version):

| Field | Type | Value |
|---|---|---|
| `gateId` | string (UUID) | the gate to open |
| `membershipId` | string (UUID) | who opens, and for which unit |
| `deviceIdentifier` | string | the phone, as the app sends it in `X-Device-Identifier` (ANDROID_ID, 16 characters; or the Keychain UUID on iOS, 36; [ADR-0007](0007-device-bound-app-login.md)) |
| `direction` | `"entry"` \| `"exit"` | as the person chose |
| `occurredAt` | integer | phone clock, milliseconds since the Unix epoch (UTC). About 1.8 × 10¹²: parse it as a 64-bit integer or a double (cJSON's `valueint` overflows), or keep the raw token |
| `eventId` | string (UUID v4) | made by the app ([ADR-0003](0003-client-generated-event-ids.md)), the same id the app reports to `POST /app/events/batch` |

Example body (compact JSON: 237 bytes with an ANDROID_ID, 257 with an iOS UUID; the whole command 270 and 290):

```json
{"gateId":"6f1c…","membershipId":"0b9e…","deviceIdentifier":"9774d56d682e549c","direction":"entry","occurredAt":1792473066221,"eventId":"3d2f…"}
```

### Result

17 bytes: a status byte and a tag that proves the controller sent it.

| Bytes | Content |
|---|---|
| 1 | Status |
| 16 | `HMAC-SHA256(key, nonce ‖ 0x00 ‖ status ‖ commandMac)`, first 16 bytes |

- `commandMac` is the 32-byte HMAC at the end of the command it answers, as received. A command shorter than 32 bytes has none: use 32 zero bytes.
- Binding the answer to the command matters because the nonce is chosen by the peripheral. Without it, a fake controller that recorded one real exchange (unpaired BLE goes in the clear) could serve the recorded nonce again and replay the recorded `ok`, and the app would report an opening that never happened. The command is the app's: its `eventId` is new each time, so its MAC is too, and no recorded answer fits it.
- The `0x00` after the nonce keeps this MAC apart from the command's (which has the version, never `0x00`, in that place).
- 17 bytes fit in one notification even at the minimum MTU (20 bytes of payload).

| Status | Name | When | The app reports |
|---|---|---|---|
| `0x00` | `ok` | the command is valid and the actuator confirmed it drove the relay | `granted` |
| `0x01` | `bad_hmac` | the command's HMAC doesn't match | `failed` · `controller_rejected` |
| `0x02` | `nonce_expired` | no nonce, used, or older than 10 s | `failed` · `controller_rejected` |
| `0x03` | `unknown_gate` | `gateId` isn't driven by this controller | `failed` · `controller_rejected` |
| `0x04` | `bad_request` | unknown version, malformed body or too short | `failed` · `controller_rejected` |
| `0x05` | `actuator_unreachable` | the command is valid, but the actuator didn't answer (or the controller's queue to the actuators is full) | `failed` · `actuator_unreachable` |
| `0x06` | `actuator_rejected` | the command is valid, but the actuator refused to open | `failed` · `actuator_rejected` |

The controller signs every answer with the nonce of that connection. Whenever there is none (nothing was read yet, whatever the status), it uses 16 zero bytes as the nonce. The app always reads a nonce before writing and verifies with it, and it refuses a nonce that isn't 16 bytes or is all zeros (it reports `ble_connection_failed` without writing), so it never accepts a zero-nonce tag.

On the app's side:

- **The tag:** the app checks it in constant time, for that nonce and the command it wrote. A Result with a wrong tag is ignored, as if it hadn't arrived, so a fake controller can't make the app log `granted`, not even by replaying a recorded answer.
- **Timeouts:** scan 8 s, connect 5 s, answer **10 s** after the write (the controller makes two requests to the actuator, each with a 3 s timeout per network operation).
- No valid answer in time: `failed` · `timeout`.
- Can't connect, read the nonce or write: `failed` · `ble_connection_failed`.
- An unknown status with a valid tag: `failed` · `controller_rejected`.
- No key for the controller on the phone, or one that doesn't decode to 32 bytes: nothing is sent; `failed` · `missing_key` or `invalid_key`.
- Data the app can't evaluate (a role or schedule mode it doesn't know, a time zone it can't read, the gate or membership missing from its data): `denied` · `invalid_role`, `invalid_schedule_mode`, `unknown_time_zone` or `not_in_synced_data`, without connecting.
- **Different keys** (usually a secret the app hasn't synced since it was regenerated) make the controller answer `bad_hmac`, but the app can't verify that answer with its own key: it logs `failed` · `timeout`. A key mismatch can't be told apart from a lost answer on the phone; the controller's own event report (M2) shows it.
- `granted` means the actuator confirmed it drove the relay. No device senses the gate itself. If the actuator's `204` is lost on the local network, the app reports `actuator_unreachable` although the relay pulsed.

### Controller checks

In this order, answering the first that fails:

1. Length and version: at least 1 + 2 + 32 bytes (`{}` is the smallest JSON), version `0x01`.
2. A nonce exists for this connection, is unused and less than 10 s old.
3. The HMAC, compared in constant time.
4. The body parses and `gateId` is one of its gates.

It authenticates (3) before it parses (4), so an unauthenticated peer never reaches the JSON parser. It doesn't check `occurredAt` (it has no clock; the nonce prevents replays). An `online` controller sets its clock by SNTP only to check a remote `cmd/open`'s `expiresAt` (`firmware/controller/main/mqtt_link.c`); these checks use only the clock counted from boot, for the nonce's age, and a `ble_only` controller has no wall clock (update, 2026-11-02). It doesn't evaluate access rules either: the app does (ADR-0004). It keeps the fields to include in its own event report.

## Why

- **JSON body:** readable in logs and in nRF Connect while building the firmware, and it grows with new fields without changing the framing. Binary would be smaller, but the command already fits in one long write.
- **HMAC outside the body:** both sides MAC the same bytes, with no canonicalization bugs.
- **Version byte:** a future format can coexist with controllers already installed.
- **Signed Result:** without it, a peripheral copying the public name and UUID could answer `ok` and the app would log an opening that never happened. A status byte (not a string) keeps the answer in one minimum-size notification.
- **Result bound to the command:** a first version signed only `nonce ‖ 0x00 ‖ status`. The nonce is the peripheral's choice, so a recorded answer could be replayed with its recorded nonce. Found while building the app's opening (T5c), before any firmware existed, and changed then.

- **Answer after the actuator (update, 2026-12-23):** at first the controller answered `ok` as soon as the command was valid, so the app said *opened* before the relay moved, and also when the actuator was off; the access log kept that `granted`, since the app's report wins ([ADR-0003](0003-client-generated-event-ids.md)). The cost is that the app waits for the actuator and the controller serves nobody else meanwhile. The protocol version stays `0x01`: the command didn't change, and an app from before reads the new statuses as unknown ones (`controller_rejected`), though it only waits 5 s.

## Accepted risks

| Risk | Impact | Mitigation |
|---|---|---|
| A relay between phone and controller forwards the signed command within 10 s and drops or delays the answer | The gate the person asked for opens while the app logs `timeout` | The command's HMAC covers `gateId`, so a relay can't open another gate or attribute the opening to someone else. The controller's own event report (M2) records the opening only if the app never reports it: the app's report wins ([ADR-0003](0003-client-generated-event-ids.md), update 2026-11-01), so the log keeps `timeout` |

## Consequences

- The firmware (M4) implements this service; the app ships a fake controller with the same rules for development and integration tests ([ADR-0010](0010-mobile-app-stack.md)).
- Changing the format means a new version byte and both sides accepting the old one while controllers are updated. New optional body fields don't.
- The secret is used as decoded bytes on both sides; the backend keeps sending it as unpadded base64url.
