# ADR-0012: Firmware stack and provisioning

- **Status:** Accepted
- **Date:** 2026-10-21
- **Updated:** 2026-11-02 (the controller's MQTT keys in NVS; only OTA is still undecided)

## Context

A site has one ESP32 controller and one ESP-01 relay per gate ([ADR-0006](0006-controller-and-actuator-devices.md)). The controller is the app's peer over BLE: it checks the signed command and answers with a signed result ([ADR-0011](0011-ble-opening-protocol.md)), then tells the gate's ESP-01 to open over the local network. Both run unattended for years, hold secrets, and parse bytes sent by phones nobody vetted. That shapes the stack:

- The BLE exchange needs fine control: MTU, long writes up to 512 bytes, a single connection.
- HMAC-SHA256 on both chips, compared in constant time.
- Each device needs its own identity and keys, but every controller (and every ESP-01) should run the same binary.
- The protocol code must be tested on a computer and in CI, without a board.

## Decision

| Concern | Choice | Why, and what it rules out |
|---|---|---|
| Controller | **ESP32-WROOM-32U** with **ESP-IDF v6.1** in C, on FreeRTOS | Espressif's own framework: BLE, NVS, crypto, Wi-Fi, MQTT and OTA from one vendor, with full control. Not Arduino (hides the IDF the project needs anyway), not Zephyr (ESP32 support behind the IDF's), not Rust (`esp-idf-svc` is less mature for BLE). Installed with Espressif's Installation Manager (`eim`), as its docs recommend. |
| BLE host | **NimBLE** | Half the RAM of Bluedroid, BLE only (the controller needs no Classic Bluetooth), and it reassembles long writes itself: the ~280-byte command always arrives as one. With Bluedroid the firmware would buffer prepare writes by hand. |
| Crypto | **mbedTLS 4 through the PSA API** (`psa_mac_compute`, `psa_mac_verify`) | Shipped with ESP-IDF v6.1, which no longer has `mbedtls_md_hmac`. `psa_mac_verify` compares in constant time. |
| JSON | **`espressif/cjson`** from the IDF Component Manager, pinned by `dependencies.lock` | ESP-IDF v6 removed its built-in `json` component. Espressif's maintained cJSON over a hand-written parser: it only sees bodies whose HMAC already matched (ADR-0011), and a mature parser is safer than new code there. The first build downloads it. |
| Actuator | **ESP-01 (ESP8266)** on a relay module driven by a pin, with **ESP8266_RTOS_SDK v3.4** (`release/v3.4`) in C, on FreeRTOS | ESP-IDF doesn't support the ESP8266. This SDK has the IDF's style (components, `menuconfig`, mbedTLS), so both firmwares read alike. Espressif calls it outdated: it builds with GNU Make, needs an older Python (3.9) and `HOSTCC="cc -Wno-implicit-int"` with today's compilers. Not the Arduino core: another language and build for a two-endpoint device. |
| Provisioning | An **NVS image** per device, generated from a CSV with ESP-IDF's `nvs_partition_gen.py` and flashed to the `nvs` partition | The same firmware for every device; identity and keys live apart from the code, and a rotated key is a new image, not a new build. Not a provisioning BLE service (another attack surface and much more code) or a serial console. Built by `firmware/controller/tools/provision.py` from the provisioning data the CMS copies as JSON, read from stdin (`pbpaste | python tools/provision.py --output ~/nvs.bin`) or `--data <file>`, so no secret goes through the command line or the shell's history; everything is checked before anything is written. Namespace `bluty`: `controller_id` (string, lower-case UUID), `secret` (blob, the 32 decoded bytes), `gate_count` (u8, 1 to 8), `gate0`…`gate7` (strings, lower-case UUIDs), and from [ADR-0014](0014-actuator-http-api-and-local-provisioning.md) `wifi_ssid`, `wifi_pass`, `ip`, `netmask`, `gateway` (strings) and per gate `gate{i}_ip` (string, its actuator's IP) and `gate{i}_key` (blob, that pair's 32-byte key). An `online` controller also gets `mqtt_url` (string) and `mqtt_ca`, `mqtt_cert`, `mqtt_key` (blobs, PEM), from `provision.py`'s `--broker`, `--ca`, `--cert` and `--key` flags, never from the CMS; the certificate's CN must be the controller id, and a `ble_only` controller gets none of them (update, 2026-11-02). Anything missing or invalid leaves the controller unprovisioned: it doesn't advertise, and never erases the partition. |
| Secrets at rest | **Unencrypted NVS for now** | NVS encryption needs flash encryption, which is irreversible on the chip. Turning both on (and secure boot) on the **controller** is a planned task before any real installation. The **actuator** can't: the ESP8266 has neither flash encryption nor secure boot (ESP8266_RTOS_SDK v3.4's "Security features" exist only for the ESP32), so its keys stay readable from its flash (update, 2026-10-24). |
| Tests | Protocol code in plain C, unit-tested with **Unity on ESP-IDF's `linux` target** | Runs on macOS and in CI with no board; the app's reference vectors (`mobile/test/features/opening/ble_protocol_test.dart`) are the shared truth. Apple clang needs `-Wno-unknown-warning-option` for mbedTLS's flags. |

## Consequences

- Two SDKs that both use `IDF_PATH`: each is activated in its own terminal (`firmware/README.md`).
- Neither build system accepts spaces in a project's path.
- Until flash encryption is on, anyone holding a controller can read its keys from the flash; anyone holding an actuator always can. The keys of a lost or stolen device must be rotated in the CMS, and actuators belong inside the gate motor's enclosure, out of reach.
- Controller events stored offline, MQTT, Wi-Fi provisioning details and OTA are decided later (M2 and M4). OTA is for the controller (4 MB of flash): the ESP-01 has 1 MB and its firmware already takes about 505 KB, so two app slots don't fit; actuators are updated by cable (update, 2026-10-24).
- Only OTA is still undecided (update, 2026-11-02): MQTT is implemented (`firmware/controller/main/mqtt_link.c`, [ADR-0002](0002-mqtt-for-device-communication.md), [ADR-0015](0015-remote-opening.md)), the Wi-Fi provisioning is in [ADR-0014](0014-actuator-http-api-and-local-provisioning.md), and BLE opens made while the broker is unreachable are kept as backup reports in an in-RAM ring of the newest 32, sent one at a time, oldest first, each dropped only on its PUBACK (`bluty_backlog.h`); a reboot loses them, the app's own report still arrives.
