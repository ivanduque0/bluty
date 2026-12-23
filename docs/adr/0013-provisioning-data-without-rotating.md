# ADR-0013: Reading a controller's secret again to provision it

- **Status:** Accepted
- **Date:** 2026-10-22
- **Updated:** 2026-11-02 (pair keys are read back too, by ADR-0014); 2026-12-23 (technicians too)

## Context

A controller's secret is shown once in the CMS, when the controller is created or its secret is rotated. Provisioning the ESP32 (ADR-0012) needs that secret. Without it, the only option was to rotate, which changes the key every phone holds: each one has to sync again before it can open, and until then the controller answers it `bad_hmac`, which the app logs as `timeout` (ADR-0011).

There are good reasons to need the secret again without wanting a new one: a board is replaced after a fault, a new controller is flashed long after it was registered, or whoever registered it didn't keep the secret.

The secret is not hashed but encrypted at rest (AES-256-GCM with `DEVICE_SECRETS_KEY`), because `/app/sync` must hand it to phones in plain form. So it can be recovered on the server; what was missing was a safe way for an administrator to do it.

## Decision

`POST /cms/contracts/:contractId/controllers/:controllerId/provisioning`, with the caller's password in the body, returns `{ controllerId, secret, gateIds }`. The CMS shows it as "Provisioning data" on each controller, with a button that copies it as JSON for `tools/provision.py`, which reads it from stdin (ADR-0014 adds the network and the pair keys to it; the controller's `connectivity` was added on 2026-11-01, so the script asks an `online` controller for its MQTT settings and refuses them for a `ble_only` one).

| Control         | How                                                                                                                                             |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| Who             | `super_admin`, and `technician` (who installs the boards with the programmer); staff get `403`                                                  |
| Step-up         | The caller's own password, checked with the same hasher as login (`400 WRONG_CURRENT_PASSWORD` when wrong). An open session alone is not enough |
| Guessing        | Rate-limited per user like changing the password (5 per minute, then `429`)                                                                     |
| Record          | Audited as `controller.view_provisioning`, without the secret; failed attempts are not audited (the rate limit bounds them)                     |
| Caching         | `Cache-Control: no-store`                                                                                                                       |
| Nothing changes | The secret is not rotated: phones keep working                                                                                                  |

`gateIds` are the gates of the actuators the controller is linked to, sorted: the same ones `/app/sync` gives phones, so the controller and the apps agree on which gates it drives.

The pair keys between a controller and its actuators (ADR-0006) are still shown once; a lost one is rotated. Reading them back the same way is decided with the actuator's firmware.

**Update, 2026-11-02:** settled by [ADR-0014](0014-actuator-http-api-and-local-provisioning.md): pair keys are read back under the same controls. A controller's provisioning data carries each linked actuator's `localKey`, and an actuator's carries `controllers` with each pair's key (`backend/src/devices/http/dto/controller-device.dto.ts`, `backend/src/devices/http/dto/actuator.dto.ts`); rotating is only needed when a key was compromised.

## Why

- **Rotating to recover** costs every resident a sync and a failed opening in the meantime, for a change of hardware that didn't compromise anything.
- **An endpoint over a script that reads the database**: a script needs the master key and database access on the machine that flashes the board, and leaves no trace of who read which secret. The endpoint keeps the master key on the server and records every read.
- **The password again**: reading a secret is more sensitive than any other device action, so a stolen or forgotten-open session must not be enough.

## Accepted risks

| Risk                                                                      | Impact                                                              | Mitigation                                                                                                                   |
| ------------------------------------------------------------------------- | ------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| A super admin's or technician's password and session are both compromised | The attacker can read every controller's secret                     | Audit log shows each read; rotate the affected secrets (ADR-0004)                                                            |
| The secret is copied out of the CMS to build the image                    | It may be left in a clipboard, a terminal history or the image file | The CMS warns against sharing it; `firmware/FLASHING.md` says to write the image outside the repo and delete it once flashed |

## Consequences

- ADR-0004's "regenerate a device secret" stays the answer to a compromised secret; this ADR covers a lost one.
- `firmware/FLASHING.md` takes the values from "Provisioning data" instead of the one-time secret.
