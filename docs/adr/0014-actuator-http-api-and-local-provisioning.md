# ADR-0014: Actuator HTTP API and provisioning on the local network

- **Status:** Accepted
- **Date:** 2026-10-22
- **Updated:** 2026-11-02 (remote opens call the actuator too; the MQTT reports carry its answer); 2026-12-23 (technicians read the provisioning data too; the BLE answer carries the actuator's outcome)

## Context

[ADR-0006](0006-controller-and-actuator-devices.md) decides that a controller (ESP32) opens a gate by asking that gate's actuator (ESP-01 on a relay module) over the site's local network: `GET /nonce`, then `POST /open {eventId, HMAC-SHA256(localKey, nonce ‖ eventId)}`, with one key per controller–actuator pair and static IPs. It leaves the wire format open: port, encodings, status codes, timeouts, the relay pulse, and how both devices get their network settings and keys.

The controller is already provisioned from an NVS image ([ADR-0012](0012-firmware-stack-and-provisioning.md)), and its secret can be read again without rotating it ([ADR-0013](0013-provisioning-data-without-rotating.md)). Pair keys are still shown once: losing one means rotating it, which means reflashing both devices.

The ESP-01 runs ESP8266_RTOS_SDK v3.4, which ships an HTTP server and client, cJSON, NVS with `nvs_partition_gen.py`, mbedTLS (`mbedtls_md_hmac`) and static IP configuration.

## Decision

### HTTP API (actuator, port 80)

| Request | Body | Answer |
|---|---|---|
| `GET /nonce` | — | `200`, `text/plain`: 32 lowercase hex characters (16 random bytes from the hardware RNG) |
| `POST /open` | `application/json`: `{"eventId": "<UUID>", "mac": "<64 lowercase hex>"}` | `204` opened; see below otherwise |

- **Nonce:** one per controller, kept by the request's source IP: a new `GET /nonce` replaces that controller's previous one. Valid for **5 seconds**, **single use**: forgotten after any `POST /open` from that IP, whatever the answer. Requests from an IP that isn't one of its controllers get `403` and never get a nonce.
- **MAC:** `HMAC-SHA256(localKey, nonce ‖ eventId)`, over the 16 raw nonce bytes and the 36 ASCII characters of `eventId`, with the pair's 32-byte key (base64url-decoded, as the CMS shows it). Compared in constant time.
- **Checks in order:** source IP is one of its controllers (`403`); body is valid JSON with both fields well formed (`400`); a nonce for that IP exists, is unused and less than 5 s old (`409`); the MAC (`401`). Only then the relay.
- **Relay:** one pulse of `pulse_ms` (default **1000 ms**) on GPIO0; while a pulse is running, another `POST /open` gets `423` (and its nonce is still spent). The relay's active level is set in provisioning (`relay_active_low`, default `true`), to be confirmed on the board: GPIO0 is also a boot strapping pin.
- **Controller side:** after an `ok` command over BLE, the controller calls `GET /nonce` then `POST /open` on that gate's actuator, with a **3 s** timeout per network operation (2 s until 2026-12-23, raised for a slow Wi-Fi) and **no retry** (the nonce is single use; a retry would start over). It logs the outcome; the app already got `granted` (ADR-0011: `granted` means the controller accepted, there is no feedback from the actuator). The controller's own event report (M2) will carry the actuator's answer.
  - **Update, 2026-12-23:** the app no longer gets `granted` before this call. The controller answers the phone with the call's outcome, mapped as below (ADR-0011).
  - **Update, 2026-11-02:** the controller makes the same call for a remote `cmd/open` (`actuator_link_open_remote` in `firmware/controller/main/actuator_link.c`), and both MQTT reports, the BLE backup report and the remote answer, carry the actuator's answer: `204` → `granted`; any other HTTP answer (or a malformed nonce) → `failed` with `actuator_rejected`; no answer, or the controller's request queue full → `failed` with `actuator_unreachable` ([docs/architecture.md](../architecture.md#6-mqtt-topics)).

### Provisioning

Both devices are provisioned from NVS images built by scripts, like the controller today.

- **Device networks belong to the contract:** a contract has one or more device networks (e.g. one at the vehicle entrance, one in the building), each with a name, SSID, password, netmask and gateway. Super admins manage them in the CMS (audited, without the password); the password is encrypted at rest like device secrets (`SecretCipher`, AES-256-GCM) and only comes back inside provisioning data. So a broken device can be replaced with an image prepared at the office, and a network's password is never lost with whoever installed it.
- **Each controller and actuator is anchored to one of its contract's networks** and gets that network's settings when provisioned. Rules:
  - A controller can only be linked to actuators on **its own network** (`409 DIFFERENT_NETWORK`): it reaches them over that network. Moving a device to another network is refused while it has links to devices on the old one; unlink first.
  - A device's IP must belong to its network (inside the netmask, not the network or broadcast address, not the gateway).
  - A network can't be deleted while devices are anchored to it.
  - Devices registered before this have no network: they can't be provisioned until one is set, and the CMS says so.
- **A network's password can be looked up on its own** ("Ver contraseña" in the CMS, e.g. to set up the access point or connect a laptop): `POST …/device-networks/:id/password` with the caller's password returns `{password}`, under ADR-0013's controls (`super_admin`, 5 per minute per user, `no-store`), audited as `device_network.view_password` without the value.

- **Controller image** (namespace `bluty`) gains: `wifi_ssid`, `wifi_pass`, `ip`, `netmask`, `gateway`, and per gate `gate{i}_ip` (its actuator's IP) and `gate{i}_key` (32-byte blob, that pair's key).
- **Actuator image** (namespace `bluty`): `actuator_id`, `wifi_ssid`, `wifi_pass`, `ip`, `netmask`, `gateway` (strings), `ctrl_count` (u8, 1–8), per controller `ctrl{i}_ip` (string) and `ctrl{i}_key` (32-byte blob), `pulse_ms` (u16, 100–10000, default 1000) and `relay_act_low` (u8, default 1: `relay_active_low` is 16 characters and NVS keys are at most 15). An actuator missing any of it doesn't connect and never drives the relay. It goes to the `nvs` partition of ESP8266_RTOS_SDK v3.4's default table (0x9000, 0x6000 bytes) and is built with ESP-IDF v6.1's `nvs_partition_gen`: the SDK's `nvs_flash` uses the same format (version 2, 4096-byte pages of 126 32-byte entries, same item types), and its own `nvs_flash`, built on the computer, read every key of such an image (T5d). The only difference from the SDK's generator is that ESP-IDF's leaves the unused pages blank instead of writing their headers, a state `nvs_flash` writes itself.
- **Both scripts read the provisioning data as JSON:** the CMS copies it ("Copiar datos") and `pbpaste | python tools/provision.py --output ~/nvs.bin` (or `--data <file>`) builds the image, so no key or password goes through the command line or the shell's history, and the whole block is checked before anything is written. The actuator's script takes `--pulse-ms` and `--relay-active-high`.
- **Reading the data without rotating** ([ADR-0013](0013-provisioning-data-without-rotating.md)'s controls: `super_admin` or `technician`, the caller's password, 5 per minute per user, audited, `no-store`):
  - The controller's `POST …/controllers/:id/provisioning` adds its `ipAddress`, its `network` (`{ssid, password, netmask, gateway}`) and, per linked actuator, `{actuatorId, gateId, ipAddress, localKey}`.
  - New `POST …/actuators/:id/provisioning` returns `{actuatorId, ipAddress, network, controllers: [{controllerId, ipAddress, localKey}]}`, audited as `actuator.view_provisioning`.
  - A device without a network: `409 DEVICE_WITHOUT_NETWORK`, after the password check, and nothing is audited.
  - The CMS shows both, each with a button that copies the data as JSON and the command that reads it.

## Why

- **Hex nonce and MAC, JSON body:** readable in logs and with `curl` while installing; the ESP-01 already has cJSON. The body is about 120 bytes.
- **A nonce per controller IP:** two controllers may open the same gate at once (ADR-0006's redundancy); one shared nonce would make one of them fail.
- **5 s nonce, 3 s timeouts, no retry:** the local network answers in milliseconds; a retry would need a new nonce, so it's the same as a new open.
- **Several networks per contract, each device anchored to one:** large sites split their devices across networks (separate buildings, a vehicle entrance with its own access point); anchoring tells each device which settings to load, and lets the backend refuse a link between devices that can't reach each other.
- **Wi-Fi settings stored per contract, not typed on site:** typing them would keep one secret fewer in the backend, but a replacement device couldn't be prepared at the office, and a forgotten network password would have nowhere to be looked up. Stored encrypted and returned only with the provisioning controls, it's no weaker than the device secrets beside it.
- **HTTP over the site's network, not ESP-NOW:** ESP-NOW (Espressif's direct chip-to-chip link, in both SDKs) would keep gates opening when the router is down and needs no IP plan, but it is point to point with no repeaters, can drop frames (the application must acknowledge and retry), ties every device to the router's channel once the controller goes online (M2), and can't be tried with `curl`. Gates are usually far apart, often only reachable through the site's network and its repeaters, so HTTP stays, as ADR-0006 decided. Speed doesn't separate them: either opens in well under a second, against a gate motor that takes seconds.

## Accepted risks

| Risk | Impact | Mitigation |
|---|---|---|
| The site's router or access points go down | No gate opens over BLE, even with the phone next to the controller | Dedicated network on its own equipment (ADR-0006); a UPS for it is an installation guideline |
| Plain HTTP on the devices' network (as ADR-0006) | An eavesdropper sees that a gate opened, never a key | Dedicated Wi-Fi network |
| A peer on that network floods `GET /nonce` with a spoofed controller IP | That controller's nonce keeps being replaced, so its opens fail while it lasts | Dedicated Wi-Fi network; the source IP filter |
| Keys and Wi-Fi password unencrypted in the controller's flash (as ADR-0012) | Someone holding a controller can read them | Flash encryption on the controller before real installations (planned); rotate on loss |
| The actuator's pair keys and the Wi-Fi password always readable from its flash: the ESP8266 has no flash encryption nor secure boot (update, 2026-10-24) | Someone holding an actuator can read its pair keys and the network's password, and sign opens for that gate from a controller's IP | The actuator inside the gate motor's enclosure, out of reach; rotate its pair keys (and change the network's password) when one is lost or stolen; dedicated Wi-Fi network |
| A super admin's password and session are both compromised | The attacker can read every contract's network password, besides the device keys (ADR-0013) | Every read is audited; change the network password and reprovision |

## Consequences

- A `device_network` table (per contract, password encrypted) and a `network_id` on `controller` and `actuator` (nullable for existing devices): a migration, CMS pages to manage networks and to anchor devices.
- `tools/provision.py` grows the controller's network and gates' actuator fields; a new script builds the actuator's image.
- The actuator's relay and boot behavior on GPIO0 must be checked on the board before any installation.
