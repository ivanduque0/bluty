# Bluty firmware

The two devices at a site ([ADR-0006](../docs/adr/0006-controller-and-actuator-devices.md), [ADR-0012](../docs/adr/0012-firmware-stack-and-provisioning.md)):

| Folder | Device | SDK |
|---|---|---|
| [`controller/`](controller) | ESP32-WROOM-32U: talks to the app over BLE ([ADR-0011](../docs/adr/0011-ble-opening-protocol.md)) and tells the gate's actuator to open | ESP-IDF v6.1 (CMake, `idf.py`), NimBLE |
| [`actuator/`](actuator) | ESP-01 (ESP8266) on its relay module: one per gate | ESP8266_RTOS_SDK v3.4 (GNU Make) |

🚧 In progress: both are skeletons that build and log a line at boot. The BLE service, provisioning and the relay come next.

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
```

Recent `setuptools` releases (82 here) no longer ship `pkg_resources`, which the SDK needs. An alias in `~/.zshrc` activates it in a terminal:

```bash
alias get_esp8266='export IDF_PATH=$HOME/esp/ESP8266_RTOS_SDK; export PATH="$HOME/esp/xtensa-lx106-elf/bin:$PATH"; source $HOME/esp/esp8266-venv/bin/activate'
```

## Build

| What | Where | Command |
|---|---|---|
| Controller firmware | `controller/` | `idf.py build` (flash with `idf.py -p <port> flash monitor`) |
| Controller unit tests, on the computer | `controller/test/host/` | `idf.py --preview build && ./build/bluty-controller-host-tests.elf` |
| Provisioning script tests | `controller/tools/` | `python -m unittest` (with ESP-IDF activated) |
| C formatting (both firmwares) | `firmware/` | `git ls-files -z '*.c' '*.h' \| xargs -0 clang-format -i` to fix, `--dry-run -Werror` to check |
| Actuator firmware | `actuator/` | `make defconfig HOSTCC="cc -Wno-implicit-int"`, then `make -j8 HOSTCC="cc -Wno-implicit-int"` |

CI (`.github/workflows/ci.yml`, job `firmware`) runs the format check, both unit test suites and `idf.py build` in the `espressif/idf:v6.1` image. The style is in [`.clang-format`](.clang-format); install the same clang-format CI uses, in any Python environment: `pip install clang-format==23.1.3`. The actuator isn't built in CI yet (its SDK isn't in that image).

`HOSTCC` lets today's clang build the SDK's configuration tool, whose ncurses check is written in old C. The unit tests run on ESP-IDF's `linux` target and exit with the number of failures.

The controller's protocol core (ADR-0011: command checks, nonce, signed Result) is the `controller/components/bluty_protocol` component, plain C with no BLE, so the unit tests build it too. It parses the command's JSON with `espressif/cjson` (ESP-IDF v6 no longer ships cJSON): the first build downloads it into `managed_components/` (not committed); `dependencies.lock` pins the version and is committed.

Settings live in each project's `sdkconfig.defaults` (`sdkconfig` is generated and not committed):

- **Controller:** BLE only with NimBLE, one connection, MTU 247; a partition table with the `nvs` partition that holds its provisioning. The protocol runs on the NimBLE host task, so its stack is 6144 bytes (the default is 4096; the firmware logs what's left after each answer) and cJSON is limited to 8 levels of nesting (a deeper body gets `bad_request`; the unit tests set the same limit).
- **Actuator:** 1 MB of flash in DOUT mode, as on the ESP-01.

The opening service (ADR-0011) is `controller/main/gatt_server.c`: it advertises the service UUID with the `bleName` in the scan response, takes one phone at a time, drops the link 15 s after connecting without an answer or 1 s after the first answer (later writes are still answered but don't extend it), and logs `Open gate <id>` for an accepted command (driving the actuator comes with ADR-0006's HTTP API).

## Provisioning a controller

Every controller runs the same firmware; its id, secret and gates come from an NVS image (ADR-0012). With ESP-IDF activated, in `controller/`, using the values the CMS shows (the secret only once, when the controller is created or its secret regenerated):

```bash
python tools/provision.py --controller-id <id> --secret=<secret> --gate <gate id> [--gate <gate id> ...] --output ~/nvs.bin
python -m esptool --port <port> write-flash 0x9000 ~/nvs.bin
```

- The script checks the input (UUIDs, a secret of 32 bytes once decoded, 1 to 8 gates, none repeated) and sizes the image to the `nvs` partition in `partitions.csv` (0x9000, 0x6000 bytes).
- The image holds the secret unencrypted: write it outside the repo and delete it once flashed (`nvs.bin` is ignored, just in case).
- Without a valid image the controller logs `Unprovisioned: …` naming the missing or invalid key, and doesn't advertise. It never erases the partition by itself.
- The image is read as written: changing a gate or regenerating the secret means a new image.
