# Bluty firmware

The two devices at a site ([ADR-0006](../docs/adr/0006-controller-and-actuator-devices.md), [ADR-0012](../docs/adr/0012-firmware-stack-and-provisioning.md)):

| Folder | Device | SDK |
|---|---|---|
| [`controller/`](controller) | ESP32-WROOM-32U: talks to the app over BLE ([ADR-0011](../docs/adr/0011-ble-opening-protocol.md)) and tells the gate's actuator to open | ESP-IDF v6.1 (CMake, `idf.py`), NimBLE |
| [`actuator/`](actuator) | ESP-01 (ESP8266) on its relay module: one per gate | ESP8266_RTOS_SDK v3.4 (GNU Make) |

🚧 In progress: the controller serves the BLE opening service and, for an accepted command, calls the gate's actuator over the device network and answers the phone with what the actuator did; the actuator serves its opening API and drives the relay; both provisioning scripts are done. The whole chain works on the boards: the app opens over BLE, the controller calls the actuator over Wi-Fi and the relay pulses. An `online` controller also speaks MQTT (below), tried on the boards too: it goes online with about 99 KB of heap free (88 KB at its lowest, during the TLS handshake), the app opens over the internet (from `cmd/open` to the relay in 1 to 1.6 s), a BLE open's backup report lands in the access log once, and unplugging it shows it offline through its Last Will. Still to do before an installation: the relay's click at power-on (below), and on the controller OTA and flash encryption (the ESP-01 can have neither: no flash encryption on the ESP8266, and 1 MB of flash doesn't hold two firmware slots; ADR-0012).

## Setup (macOS)

Neither build system accepts spaces in a project's path. Both SDKs use `IDF_PATH`: use **one terminal per SDK**.

### Controller: ESP-IDF v6.1

Installed with Espressif's Installation Manager CLI ([docs](https://docs.espressif.com/projects/idf-im-ui/en/latest/)):

```bash
brew tap espressif/eim
brew install eim
eim install -i v6.1
```

Then, in each terminal:

```bash
. ~/.espressif/tools/activate_idf_v6.1.sh
```

### Actuator: ESP8266_RTOS_SDK v3.4

From the [SDK's guide](https://docs.espressif.com/projects/esp8266-rtos-sdk/en/release-v3.4/get-started/index.html), with Python 3.9 in its own environment (the SDK pins packages today's Python can't install):

```bash
mkdir -p ~/esp && cd ~/esp
curl -LO https://dl.espressif.com/dl/xtensa-lx106-elf-gcc8_4_0-esp-2020r3-macos.tar.gz
tar -xzf xtensa-lx106-elf-gcc8_4_0-esp-2020r3-macos.tar.gz
git clone -b release/v3.4 --recursive https://github.com/espressif/ESP8266_RTOS_SDK.git

curl -LsSf https://astral.sh/uv/install.sh | sh
uv venv --python 3.9 ~/esp/esp8266-venv
source ~/esp/esp8266-venv/bin/activate
uv pip install -r ~/esp/ESP8266_RTOS_SDK/requirements.txt
uv pip install pip "setuptools<70"
# ESP-IDF v6.1's NVS generator (same version), for the actuator's provisioning image
uv pip install esp-idf-nvs-partition-gen==0.1.9
```

With the generator there too, everything for the actuator (build, flash, provisioning image) is done in its own terminal. It's the version ESP-IDF v6.1 ships, so both give the same image byte for byte.

Recent `setuptools` releases (82 here) no longer ship `pkg_resources`, which the SDK needs. An alias in `~/.zshrc` activates it in a terminal:

```bash
alias get_esp8266='export IDF_PATH=$HOME/esp/ESP8266_RTOS_SDK; export PATH="$HOME/esp/xtensa-lx106-elf/bin:$PATH"; source $HOME/esp/esp8266-venv/bin/activate'
```

## Build

| What | Where | Command |
|---|---|---|
| Controller firmware | `controller/` | `idf.py build` (flash with `idf.py -p <port> flash monitor`) |
| Controller unit tests, on the computer | `controller/test/host/` | `idf.py --preview build && ./build/bluty-controller-host-tests.elf` |
| Actuator unit tests, on the computer | `actuator/test/host/` | `idf.py --preview build && ./build/bluty-actuator-host-tests.elf` (ESP-IDF v6.1, not the ESP8266 SDK) |
| Provisioning script tests | `controller/tools/`, `actuator/tools/` | `python -m unittest` (with ESP-IDF v6.1 activated, both) |
| C formatting (both firmwares) | `firmware/` | `git ls-files -z '*.c' '*.h' \| xargs -0 clang-format -i` to fix, `--dry-run -Werror` to check |
| Actuator firmware | `actuator/` | `make defconfig HOSTCC="cc -Wno-implicit-int"`, then `make -j8 HOSTCC="cc -Wno-implicit-int"` |

CI (`.github/workflows/ci.yml`, job `firmware`) runs the format check, both firmwares' unit tests, both provisioning script suites and `idf.py build` in the `espressif/idf:v6.1` image. The style is in [`.clang-format`](.clang-format); install the same clang-format CI uses, in any Python environment: `pip install clang-format==23.1.3`. The actuator firmware itself isn't built in CI yet (its SDK isn't in that image).

The firmware the [programmer](programmer/README.md#after-changing-a-firmware) flashes is committed in `controller/dist/` and `actuator/dist/`: make it again after changing a firmware's source. A programmer test checks it's current.

`HOSTCC` lets today's clang build the SDK's configuration tool, whose ncurses check is written in old C. The unit tests run on ESP-IDF's `linux` target and exit with the number of failures.

The controller's protocol core (ADR-0011: command checks, nonce, signed Result) is the `controller/components/bluty_protocol` component, plain C with no BLE, so the unit tests build it too, as they build `bluty_actuator` (the actuator's `POST /open` body, checked against the actuator's own reference vector), `bluty_config` and `bluty_messages`. That last one holds the MQTT messages of docs/architecture.md §6, checked against the simulated controller's: the topics, the heartbeat (a `firmware` or `rssi` the backend would refuse is left out), the Last Will, `cmd/open` read as the simulator reads it (invalid → dropped, at or past `expiresAt` → ignored), the remote report and the BLE backup report (none when the backend would refuse it: an id that isn't a UUID, a device identifier that isn't printable ASCII), `bluty_backlog`, the ring the BLE backup reports wait in, and `bluty_seen`, the `cmd/open` commands acted on recently (both below). It parses the command's JSON with `espressif/cjson` (ESP-IDF v6 no longer ships cJSON): the first build downloads it into `managed_components/` (not committed); `dependencies.lock` pins the version and is committed.

Settings live in each project's `sdkconfig.defaults` (`sdkconfig` is generated and not committed; an existing one keeps its old values, see **Memory** below):

- **Controller:** BLE only with NimBLE, one connection, MTU 247, alongside Wi-Fi as a station (ESP-IDF's default BLE/Wi-Fi coexistence); a partition table with the `nvs` partition that holds its provisioning; `CONFIG_LWIP_SNTP_MAX_SERVERS=3` for `mqtt_link.c`'s three SNTP servers. The protocol runs on the NimBLE host task, so its stack is 6144 bytes (the default is 4096; the firmware logs what's left after each answer) and cJSON is limited to 8 levels of nesting (a deeper body gets `bad_request`; the unit tests set the same limit).
- **Actuator:** 1 MB of flash in DOUT mode, as on the ESP-01.

The opening service (ADR-0011) is `controller/main/gatt_server.c`: it advertises the service UUID with the `bleName` in the scan response, takes one phone at a time, drops the link 15 s after connecting without an answer, 12 s after accepting a command whose actuator's outcome never came, or 1 s after the first answer (later writes are still answered but don't extend it), and logs `Open gate <id>` for an accepted command. It then hands the open to `controller/main/actuator_link.c`, off the NimBLE task: the controller joins its device network with its static IP and calls that gate's actuator (ADR-0014): `GET /nonce`, then `POST /open` with the body `controller/components/bluty_actuator` signs with the pair's key, 3 s per network operation (connect, send, each read), no retry, one HTTP client per open, closed afterwards. The outcome is `granted` (204), `actuator_rejected` (the actuator answered anything else, its nonce included) or `actuator_unreachable` (no answer, or the queue of 4 opens was full); for a BLE open, `gatt_server.c` answers the phone with it (ADR-0011) and then it goes into the backup report. With its static IP (no DHCP) it uses the gateway as its DNS server, for SNTP.

An `online` controller (one provisioned with `mqtt_url`) then starts `controller/main/mqtt_link.c` (ADR-0002, ADR-0015, docs/architecture.md §6), on ESP-MQTT (`espressif/mqtt`, which ESP-IDF v6 no longer ships), MQTT 3.1.1:

- **Online only when it can open:** it waits for the time from SNTP (`pool.ntp.org`, then `time.google.com` and `time.cloudflare.com` when one doesn't answer; lwIP retries after 15 s, doubling up to 150 s, and the log says so once a minute), because `cmd/open` expires by the wall clock, and only then connects, with mutual TLS (the CA, its certificate and key from the NVS image; a broker given by its IP must have the name `bluty-broker` in its certificate, one given by its domain, the domain), its controller id as client id, a 60 s keepalive and the Last Will `{"online": false}` on its status topic. Until then it sends no heartbeat, so the backend sees it offline and answers `controller_offline` at once.
- **Heartbeat** on every connection and every 60 s: its firmware version and the Wi-Fi RSSI. The connection log shows the free heap and its lowest point, to size TLS on the board.
- **`cmd/open`:** read as the simulator reads it (invalid or expired → dropped, a gate that isn't one of its own → dropped), handed to the actuator link once per `eventId`, and its outcome published as the remote report (dropped when the connection is down, since the backend answered `controller_timeout` by then). QoS 1 delivers at least once, so the controller remembers the last 8 commands it acted on until each one's `expiresAt`: a redelivery is ignored while the gate is opening and answered again with the same outcome after, never opened twice. Only more than 8 opens within one 15 s window would push one out early.
- **BLE backup reports:** every BLE open's outcome goes into a ring of 32 (about 4 KB: the ids kept as 16 bytes), sent one at a time, oldest first; each leaves only on its PUBACK, and a lost connection sends the waiting one again (the backend ignores duplicates by `eventId`). Full, the newest overwrites the oldest. A reboot loses them: they're the backup of the app's own reports.
- Everything that touches the client runs on its own task (`bluty_mqtt`), fed by a queue that never blocks the NimBLE task or the actuator link.
- **Memory** (no PSRAM, alongside Wi-Fi and BLE): mbedTLS allocates its buffers only while it sends or receives and frees the parsed certificates after the handshake (`sdkconfig.defaults`). An existing `sdkconfig` keeps its old values: delete it, or run `idf.py menuconfig`, to pick these up.

The actuator (ADR-0014) joins its device network with its static IP and serves `GET /nonce` and `POST /open` on port 80; an accepted open pulses the relay on GPIO0 for `pulse_ms`. Its logic is in two plain C components that both SDKs build: `actuator/components/actuator_api` (a nonce per controller IP, 5 s and single use; the checks in the ADR's order; the relay's busy time) and `actuator/components/actuator_config` (the NVS image). The HMAC and the random bytes come through ports (`actuator_ports_t`): mbedTLS 2 and the hardware RNG on the ESP-01 (`actuator/main/ports.c`), PSA in the unit tests, which build both components on ESP-IDF v6.1's `linux` target (each has a `CMakeLists.txt` for that and a `component.mk` for the firmware). Without a valid image it logs `Unprovisioned: …`, doesn't join the network and leaves GPIO0 alone. The HTTP server has a single task, so no client may hold it: a `POST /open` from an IP that isn't one of its controllers gets `403` before its body is read, each read waits at most 2 s, and a connection lives at most 5 s (a nonce's lifetime) before the server drops it, however slowly the client sends (so the controller doesn't keep a connection for the next open).

On the board (ESP-01S relay module: GPIO0 through an optocoupler, active low), the relay clicks for an instant at power-on, before any code runs: a power-up transient of the module, which the firmware can't prevent. Wired to a gate motor, that could be an opening every time power comes back. The fix for the ESP-01S-Relay-v4.0: a 470 µF capacitor across the optocoupler's pins 1 (+, LED anode) and 2 (−, cathode), which holds the LED off while power comes up. It also delays the relay's closing (about 0.2 s with the usual 1 kΩ LED resistor) and makes it release a bit later: fine with the default 1000 ms pulse, but a short `--pulse-ms` may not close it at all. To confirm with the real motor before an installation: no opening at power-on, one opening per command.

## Provisioning

Every controller runs the same firmware, and so does every actuator; each one's identity, keys and Wi-Fi settings come from an NVS image (ADR-0012, ADR-0014) built by its `tools/provision.py` from the provisioning data the CMS copies as JSON ("Copiar datos" in the device's **Provisioning data**). The script reads it from stdin or from `--data <file>`, so nothing secret goes through the command line. Step by step, flashing included: [FLASHING.md](FLASHING.md); or with a window instead of the terminal: [`programmer/`](programmer/README.md), which signs in to the CMS, runs these same scripts, flashes the board and shows what it prints.

```bash
pbpaste | python tools/provision.py --output ~/nvs.bin   # controller/: ESP-IDF v6.1 terminal; actuator/: get_esp8266
```

- Both scripts check everything before writing anything (UUIDs, 32-byte keys, 1 to 8 gates or controllers, the network's SSID, password, netmask and gateway, every IP a host of the network that isn't the gateway); on bad input they print one line, exit with 2 and write nothing. Unknown JSON fields are ignored. The actuator's script also refuses two controllers with the same IP, as its firmware does (the actuator tells them apart by IP); the CMS can't give it such data (a controller's IP is unique in its contract), so it guards against data edited by hand.
- **Controller image** (`partitions.csv`: `nvs` at 0x9000, 0x6000 bytes), namespace `bluty`: `controller_id`, `secret`, `wifi_ssid`, `wifi_pass`, `ip`, `netmask`, `gateway`, `gate_count`, and per gate `gate{i}`, `gate{i}_ip` (its actuator's IP), `gate{i}_key` (that pair's key). An `online` controller also gets `mqtt_url` and the blobs `mqtt_ca`, `mqtt_cert` and `mqtt_key` (PEM), from `--broker`, `--ca`, `--cert` and `--key`: the CMS sends the `connectivity`, and the script requires the four flags for `online` and refuses them for `ble_only`. Without `mqtt_url` the firmware is BLE only; with it, the three files are required, each 1 to 2048 bytes of PEM, and loaded at their size (no PSRAM). Its unit tests load `controller/test/host/main/fixtures/nvs_fixture.bin` (`ble_only`), the script's output for `nvs_fixture.json` next to it, and `nvs_online_fixture.bin`, the same data as `online` with the test certificates in `fixtures/mqtt/` (a test CA's certificate and a client certificate and key for the fixture's controller; the CA's key wasn't kept). Script tests check both images are current.
- **Actuator image** (the SDK's default `partitions_singleapp.csv`: `nvs` at 0x9000, 0x6000 bytes), namespace `bluty`: `actuator_id`, `wifi_ssid`, `wifi_pass`, `ip`, `netmask`, `gateway`, `ctrl_count`, per controller `ctrl{i}_ip` and `ctrl{i}_key`, `pulse_ms` (`--pulse-ms`, default 1000) and `relay_act_low` (1 unless `--relay-active-high`). It's built with ESP-IDF v6.1's generator: ESP8266_RTOS_SDK v3.4's `nvs_flash` uses the same format (version 2) and reads its images (ADR-0014).
- The images hold keys and the Wi-Fi password unencrypted: write them outside the repo and delete them once flashed (`nvs.bin` is ignored, just in case).
- Without a valid image the controller logs `Unprovisioned: …` naming the missing or invalid key, and doesn't advertise. It never erases the partition by itself. The image is read as written: changing a gate, a link, the network or a key means a new image.
