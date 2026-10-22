# Building, flashing and provisioning the boards

Step-by-step commands for doing it by hand. Setting up the two SDKs is in [README.md](README.md); why things are this way is in ADR-0011 (BLE protocol) and ADR-0012 (stack and provisioning).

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

It ends with `Project build complete`. The first build downloads `espressif/cjson` and takes a few minutes; later ones only rebuild what changed. If `sdkconfig.defaults` changed, delete `sdkconfig` first so the build picks the change up.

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
| `Controller <id> (BLUTY-…), N gate(s)` then `Advertising as BLUTY-…` | Provisioned and waiting for a phone |
| `Phone connected` / `Phone disconnected (reason …)` | A phone came and went |
| `Open gate <id> (entry, event …)` | An accepted command (the relay comes with the actuator) |
| `Command rejected, status 0x0N` | `01` bad HMAC, `02` nonce missing, used or expired, `03` gate not on this controller, `04` bad request |
| `Host task stack left: N bytes` | Free stack after each answer: it must never get near 0 |
| `W spi_flash: Detected size(4096k) larger than … (2048k)` | Harmless: the board has 4 MB, the firmware uses less than 2 |

### 4. Provision it (once per controller, or after a new secret)

1. In the CMS, the controller must exist and be linked to the actuators of its gates. In its row's actions, open **Provisioning data** and confirm your password. It shows the id, the current secret and the gates, plus the command below ready to copy. Nothing is rotated, so no phone has to sync again (ADR-0013).
2. Build the image. Write it outside the repo, because it holds the secret:

   ```bash
   python tools/provision.py \
     --controller-id <controller id> \
     --secret=<secret> \
     --gate <gate id> --gate <another gate id> \
     --output ~/nvs.bin
   ```

   It checks everything first: UUIDs, a 32-byte secret, and 1 to 8 gates with none repeated. It exits with an error and writes nothing if something is wrong. Keep the `=` in `--secret=`: about 1 secret in 64 starts with `-`, which would otherwise be read as an option.
3. Flash it to the `nvs` partition, then delete it:

   ```bash
   python -m esptool --port <port> write-flash 0x9000 ~/nvs.bin
   rm ~/nvs.bin
   ```

4. Check the log (step 3): `Advertising as BLUTY-…`, with the name the CMS shows for that controller.

Changing a gate or regenerating the secret means building and flashing a new image the same way.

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

> Its firmware and its flashing are still being built (T5). These steps build today's skeleton; flashing hasn't been tried on a board yet.

In `firmware/actuator/`, in a terminal with `get_esp8266`:

```bash
make defconfig HOSTCC="cc -Wno-implicit-int"   # once, or after changing sdkconfig.defaults
make -j8 HOSTCC="cc -Wno-implicit-int"
make flash ESPPORT=<port> HOSTCC="cc -Wno-implicit-int"
make monitor ESPPORT=<port> HOSTCC="cc -Wno-implicit-int"   # Ctrl+] leaves
```

The ESP-01 has no USB of its own: it needs a USB-serial adapter for ESP-01. To flash, it must boot with **GPIO0 low**, which many adapters do with a switch or button. For a normal run, boot it with GPIO0 high.
