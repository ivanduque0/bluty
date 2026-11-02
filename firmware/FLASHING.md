# Building, flashing and provisioning the boards

Step-by-step commands for doing it by hand. Setting up the two SDKs is in [README.md](README.md); why things are this way is in ADR-0011 (BLE protocol), ADR-0012 (stack and provisioning) and ADR-0014 (actuator API, networks and provisioning).

## Before anything

- **One SDK per terminal.** Both use `IDF_PATH`, so never activate both in the same terminal:
  - ESP32 controller: `. ~/.espressif/tools/activate_idf_v6.1.sh`
  - ESP-01 actuator: `get_esp8266`
- **No spaces in paths.** Neither build system accepts them.
- **Use a USB data cable.** Many charging cables have no data lines, and the board never shows up.
- **Find the port** after plugging the board in:

  ```bash
  ls /dev/cu.*
  ```

  The board is the new entry. This ESP32 board has a WCH chip, so it shows up as `/dev/cu.wchusbserial…`. A CP210x shows up as `/dev/cu.SLAB_USBtoUART` or `/dev/cu.usbserial-…`. Below, `<port>` stands for it.

## ESP32 controller

All commands run in `firmware/controller/` with ESP-IDF activated.

### 1. Build

```bash
idf.py build
```

It ends with `Project build complete`. The first build downloads `espressif/cjson` and `espressif/mqtt` and takes a few minutes; later ones only rebuild what changed. If `sdkconfig.defaults` changed, delete `sdkconfig` first so the build picks the change up.

### 2. Flash the firmware

```bash
idf.py -p <port> flash
```

This writes the bootloader (0x1000), the partition table (0x8000) and the app (0x10000). It **doesn't touch the `nvs` partition** (0x9000), so the provisioning survives a firmware update.

If it says `Failed to connect`, hold the board's **BOOT** button, run the command again, and let go once `Connecting...` moves on.

### 3. Watch the log

```bash
idf.py -p <port> monitor
```

It resets the board and prints its log. **Ctrl+]** leaves. To build, flash and watch in one go: `idf.py -p <port> flash monitor`.

What to expect:

| Log line | Meaning |
|---|---|
| `Unprovisioned: not provisioned (no bluty namespace); not advertising` | No image was flashed yet: step 4 |
| `Unprovisioned: <key> is missing` / `is not …` | The image is incomplete or wrong: build it again |
| `Unprovisioned: can't read the nvs partition (…); not advertising` | The `nvs` partition couldn't be opened (the firmware never erases it to recover): flash the firmware (step 2) and the image (step 4) again, or start over (below) |
| `Controller <id> (BLUTY-…), N gate(s)` then `Advertising as BLUTY-…` | Provisioned and waiting for a phone |
| `BLE didn't start (…)` | The BLE stack or the opening service couldn't start: no phone can find it. Restart the controller and report it |
| `No BLE address: not advertising` / `Can't advertise (…)` | BLE started but the controller couldn't get an address or start advertising: no phone can find it. Restart the controller and report it |
| `The link to the actuators didn't start (…)` | Wi-Fi or the link's task couldn't start: BLE still answers, but no gate opens, and an `online` controller doesn't start MQTT either. Restart the controller and report it |
| `ble_only: no MQTT` | A `ble_only` controller (no MQTT settings in its image): it only opens over BLE |
| `The link to the broker didn't start (…): BLE only` | The MQTT task couldn't start: it opens over BLE only until a restart |
| `Phone connected` / `Phone disconnected (reason …)` | A phone came and went |
| `Joined <ssid>` | Connected to the device network, with its static IP |
| `Not connected to <ssid> (reason <n>); retrying` | It can't join (or lost) the network and keeps trying; logged once per reason and then once a minute (the reasons are ESP-IDF's `wifi_err_reason_t`: e.g. 201 no access point with that SSID in range, 15 or 204 wrong password). BLE keeps working, but no gate opens meanwhile |
| `Open gate <id> (entry, event …)` | An accepted command; the gate's actuator is called next |
| `Gate <id>: actuator <ip> opened` | The actuator answered `204`: its relay pulsed |
| `Gate <id>: actuator <ip> answered <code> to …` | The actuator refused (ADR-0014: `403` this controller's IP isn't one of its controllers, `400` bad body, `409` nonce expired, `401` wrong link key, `423` relay already pulsing). `… to GET /nonce` means it refused before any `POST /open` (usually `403`); the outcome is `actuator_rejected` either way |
| `Gate <id>: actuator <ip> sent a nonce that isn't 32 hex characters …` | The answer to `GET /nonce` was empty, cut short or not a nonce (something else at that IP?) |
| `Gate <id>: not opened, the link to the actuators is busy or down` | Wi-Fi or the link didn't start (see the line at boot), or opens are piling up because the network doesn't answer |
| `Gate <id>: no memory for the HTTP client` | Out of memory: restart the controller and report it |
| `Gate <id>: actuator <ip> unreachable (…)` / `unreachable on POST /open (…)` | No answer within 2 s (to `GET /nonce`, or to `POST /open` after a nonce): the actuator is off, out of the network, or at another IP. There is no retry. Over BLE the phone already showed the gate as opened (the outcome only goes into the backup report); over the internet the outcome goes back to the backend as the remote report and the app shows the failure |
| `Command rejected, status 0x0N` | `01` bad HMAC, `02` nonce missing, used or expired, `03` gate not on this controller, `04` bad request |
| `Crypto failed: no Result to send, dropping the link` | The controller couldn't build its answer to a command: it drops the phone's link without answering. Report it |
| `Host task stack left: N bytes` | Free stack after each answer: it must never get near 0 |
| `No time from SNTP yet: not connecting to the broker` | `online` only, once a minute: no answer from the SNTP servers yet (no internet on the device network, or no DNS through its gateway). It doesn't connect until the clock is set, so the backend sees it offline; BLE keeps working |
| `SNTP didn't start (…); trying again` | `online` only: tried again every 10 s |
| `Time set by SNTP` | `online` only: the clock is set; it connects to the broker next |
| `The MQTT client didn't start (…): BLE only` | `online` only: it opens over BLE only until a restart |
| `Connected to <url>: online (heap free N bytes, lowest N)` | Connected with mutual TLS and subscribed to `cmd/open`; the CMS shows it online with its signal. The heap figures size TLS on the board |
| `Disconnected from the broker; N BLE report(s) kept` | Lost the connection; it reconnects on its own and sends the kept BLE backup reports then |
| `Broker unreachable (TLS 0x…, socket errno N)` | No TLS connection to the broker: it's down, the image has the wrong IP, or this computer's IP isn't in the broker's certificate (`docker/mosquitto/certs.sh broker <ip>`, then restart mosquitto). It keeps retrying |
| `The broker refused the connection (N)` | The broker answered but refused it: check the controller's certificate (CN = its controller id, signed by the CA) and the broker's ACLs |
| `cmd/open <id>: gate <id> (entry\|exit)` | A remote open, handed to the gate's actuator; the outcome goes back as the remote report |
| `cmd/open ignored: not a valid command` / `cmd/open <id> ignored: expired` / `… gate <id> isn't one of this controller's` | Dropped, with no report: the backend answers `controller_timeout` to the app |
| `cmd/open <id> ignored: already opening` / `cmd/open <id> already handled: answered again, not opened` | The broker delivered the same command again (QoS 1 is at least once): the gate isn't opened twice; once its outcome is known, it's published again |
| `Answer to cmd/open <id> lost: not connected` | The connection dropped during the remote open: its outcome isn't sent (the backend already answered `controller_timeout`) |
| `BLE report of <id> not kept: the backend would refuse it` | A BLE open whose event id or device identifier the backend would refuse: no backup report for it |
| `Busy: an event was dropped (kind N)` | The MQTT task's queue was full: report it |
| `W spi_flash: Detected size(4096k) larger than … (2048k)` | Harmless: the board has 4 MB, the firmware uses less than 2 |

### 4. Provision it (once per controller, or after a new secret, a new link or a network change)

1. In the CMS, the controller must exist, be anchored to a network and be linked to the actuators of its gates. In its row's actions, open **Provisioning data** and confirm your password. It shows the id, the current secret, the gates, its IP, its network and each actuator (gate id, IP, link key), and the command to run: for an `online` controller, with the MQTT flags below and its certificate's paths filled in (replace `<this-computer-ip>`). Nothing is rotated, so no phone has to sync again (ADR-0013).
2. Click **Copiar datos**: it copies all of it as JSON. Then, without copying anything else, build the image in `firmware/controller/` (ESP-IDF activated). Write it outside the repo, because it holds the secret, the Wi-Fi password and the link keys:

   ```bash
   pbpaste | python tools/provision.py --output ~/nvs.bin
   ```

   `pbpaste` is macOS; on Linux, `xclip -selection clipboard -o | python tools/provision.py --output ~/nvs.bin`. Or paste the data into a file outside the repo and run `python tools/provision.py --data ~/controller.json --output ~/nvs.bin` (delete the file afterwards). The data never goes through the command line, so nothing secret ends up in the shell's history.

   An `online` controller (its connectivity in the CMS) also needs its MQTT settings, which never come from the CMS: the CA's key stays on this computer. Once per controller, from the repo's root, create its certificate with its controller id as CN, and make the broker's certificate valid for this computer's IP on the network the board joins (after `docker/mosquitto/certs.sh init`, once; docker/mosquitto/README.md):

   ```bash
   docker/mosquitto/certs.sh client <controller id>
   docker/mosquitto/certs.sh broker <this computer's IP> && docker compose restart mosquitto
   ```

   Then add them to the image (paths from `firmware/controller/`):

   ```bash
   C=../../docker/mosquitto/certs
   pbpaste | python tools/provision.py --output ~/nvs.bin --broker mqtts://<this computer's IP>:8883 \
     --ca $C/ca.crt --cert $C/<controller id>.crt --key $C/<controller id>.key
   ```

   It checks everything first: UUIDs, a 32-byte secret and link keys, 1 to 8 gates with none repeated, exactly one actuator per gate, an SSID of 1 to 32 bytes, a Wi-Fi password of 8 to 63 printable ASCII characters, a contiguous netmask of at least /8, and every IP (its own and its actuators') a host of the network that isn't the gateway. For MQTT: all four flags for an `online` controller and none for a `ble_only` one, an `mqtts://` broker (port 8883 when left out), PEM files of at most 2048 bytes, and a certificate signed by the CA, with the controller id as CN and the key that matches it. If anything is wrong it prints one line, exits with 2 and writes nothing. Data copied before the CMS sent the connectivity is refused: copy it again.
3. Flash it to the `nvs` partition, then delete it:

   ```bash
   python -m esptool --port <port> write-flash 0x9000 ~/nvs.bin
   rm ~/nvs.bin
   ```

4. Check the log (step 3): `Advertising as BLUTY-…`, with the name the CMS shows for that controller. An `online` controller also logs `Time set by SNTP` and then `Connected to mqtts://…: online`; the CMS then shows it online, with its Wi-Fi signal.

Changing a gate, a link, the network or regenerating the secret means building and flashing a new image the same way. An image from before the networks (no Wi-Fi settings or actuators' IPs and keys) is now unprovisioned: build it again from the CMS.

### Starting over

```bash
idf.py -p <port> erase-flash
```

**It wipes everything, the provisioning included.** Flash the firmware (step 2) and the image (step 4) again afterwards.

### Unit tests (no board needed)

```bash
cd test/host && idf.py --preview build && ./build/bluty-controller-host-tests.elf
cd ../../tools && python -m unittest
```

## ESP-01 actuator

Tried on an ESP-01S relay module (relay on GPIO0 through an optocoupler, active low, the script's default). Its relay clicks for an instant at power-on, before any code runs: test that with the real gate motor before an installation (README.md).

Everything for the actuator is done in `firmware/actuator/`, in a terminal with `get_esp8266` (the generator for its image is installed there too, README.md):

```bash
make defconfig HOSTCC="cc -Wno-implicit-int"   # once, or after changing sdkconfig.defaults
make -j8 HOSTCC="cc -Wno-implicit-int"
make flash ESPPORT=<port> HOSTCC="cc -Wno-implicit-int"
make monitor ESPPORT=<port> HOSTCC="cc -Wno-implicit-int"   # Ctrl+] leaves
```

The ESP-01 has no USB of its own: it needs a USB-serial adapter for ESP-01. To flash, it must boot with **GPIO0 low**, which many adapters do with a switch or button. For a normal run, boot it with GPIO0 high.

### Provision it

`make flash` writes the bootloader (0x0), the partition table (0x8000) and the firmware (0x10000), never the `nvs` partition: until the image below is flashed, it logs `Unprovisioned: not provisioned (no bluty namespace)`.

1. In the CMS, the actuator must be anchored to a network and linked to at least one controller. In its row's actions, open **Provisioning data** and confirm your password: it shows its id, IP, network and each controller that drives it (id, IP, link key).
2. Click **Copiar datos**, then, without copying anything else, build the image in the same terminal (the generator is ESP-IDF's, installed in `esp8266-venv`; ESP8266_RTOS_SDK v3.4 reads its images, see ADR-0014). If it says `couldn't write the image`, that terminal doesn't have the generator: `pip install esp-idf-nvs-partition-gen==0.1.9`.

   ```bash
   pbpaste | python tools/provision.py --output ~/nvs.bin
   ```

   Linux and `--data <file>` work as for the controller. Options: `--pulse-ms 1000` (how long the relay closes, 100 to 10000 ms) and `--relay-active-high` for a relay module that closes with GPIO0 high (the default is active low). The checks are the controller's: a UUID id, 1 to 8 controllers with no id or IP repeated, 32-byte link keys, the same network rules, and every IP a host of the network that isn't the gateway.
3. Flash it to the `nvs` partition (0x9000, 0x6000 bytes in the SDK's default `partitions_singleapp.csv`), with GPIO0 low, then delete it (the output says `Wrote 24576 bytes … at 0x00009000`):

   ```bash
   python $IDF_PATH/components/esptool_py/esptool/esptool.py --chip esp8266 --port <port> --baud 115200 write_flash 0x9000 ~/nvs.bin
   rm ~/nvs.bin
   ```

   `make flash` doesn't touch that partition, so the provisioning survives a firmware update.

### What it logs

| Line | Meaning |
|---|---|
| `Unprovisioned: <key> is missing` (or invalid, or `not provisioned (no bluty namespace)`) | No valid image: it doesn't join the network and leaves GPIO0 alone |
| `Unprovisioned: ctrl<i>_ip is repeated; relay untouched` | Two controllers in the image have the same IP: only from an image not built by `tools/provision.py`, which refuses it. Fix the controllers' IPs and build the image again |
| `Unprovisioned: can't read the nvs partition (…); relay untouched` | The `nvs` partition couldn't be opened (the firmware never erases it to recover): flash the firmware (`make flash`) and the image (step 3) again |
| `Actuator <id>: <n> controller(s), <ms> ms pulse` | Provisioned; it joins the network and serves on port 80 |
| `Joined <ssid>` | Connected to the device network, with its static IP |
| `Not connected to <ssid> (reason <n>); retrying` | It can't join (or lost) the network and keeps trying; logged once per reason and then once a minute. The reason is ESP8266_RTOS_SDK's `wifi_err_reason_t` (`esp_wifi_types.h`): e.g. 201 no access point with that SSID in range, 15 or 204 wrong password |
| `Relay timer failed (…); not opening` | The relay's release couldn't be armed, so it wasn't closed; the controller got `500` |
| `POST /open from <ip>: 204` | The relay pulses; other codes say why not (ADR-0014: 403 not one of its controllers, 400 bad body, 409 no valid nonce, 401 wrong MAC, 423 relay already pulsing) |
| `GET /nonce from <ip>: 403` | A request from an IP that isn't one of its controllers |

### Try it without the controller

From a computer on the device network, with the IP of one of its controllers (a static IP on that computer, for a test):

```bash
curl -i http://<actuator-ip>/nonce            # 200 and 32 hex characters, valid for 5 seconds
curl -i -X POST http://<actuator-ip>/open -d '{"eventId":"<uuid>","mac":"<hex>"}'
```

The MAC is `HMAC-SHA256(link key, nonce bytes ‖ eventId)` in hex; from any other IP both requests get `403`.

### Unit tests (no board needed)

```bash
cd tools && python -m unittest   # with ESP-IDF v6.1 activated
cd ../test/host && idf.py --preview build && ./build/bluty-actuator-host-tests.elf   # also ESP-IDF v6.1
```
