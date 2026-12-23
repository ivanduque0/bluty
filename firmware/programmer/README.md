# Bluty programmer

A desktop program that flashes and provisions the ESP32 controller and the ESP-01 actuator without the terminal, and shows what they print. It does what [FLASHING.md](../FLASHING.md) explains step by step. Design: [`design/bluty-programmer.fig`](design/bluty-programmer.fig) (OpenPencil).

## Run it

It needs Python 3.14 with Tk (on macOS, `brew install python-tk@3.14`), the backend running and an account with the **technician** or **super admin** role (a super admin creates them in the CMS, *CMS users*; staff can't sign in). From `firmware/programmer/`:

```bash
python3.14 -m venv --clear ~/.venvs/bluty-programmer
~/.venvs/bluty-programmer/bin/python -m pip install -r requirements.txt
~/.venvs/bluty-programmer/bin/python -m bluty_programmer
```

Next time only the last line is needed, and the second one after `requirements.txt` changes. `python3` may be another version, without Tk; `--clear` starts over, so two versions never mix in the same environment.

It connects to `http://localhost:3000`. For another backend, copy [`.env-example`](.env-example) to `.env` (not committed), set `BLUTY_API_URL` there and open the program again; the sign-in then shows which one:

```bash
cp .env-example .env
```

It compiles nothing: it flashes the firmware committed in `controller/dist/` and `actuator/dist/`, so no SDK is needed. The summary before loading shows its version and build date, and warns when the source changed after it was made.

### After changing a firmware

Make its `dist/` again and commit it with the change. It needs both SDKs ([setup](../README.md#setup-macos)); name a board to make only that one:

```bash
~/.venvs/bluty-programmer/bin/python -m bluty_programmer.make_dist
~/.venvs/bluty-programmer/bin/python -m bluty_programmer.make_dist controller
```

It builds in `build/dist/` from `sdkconfig.defaults`, apart from your own build, and writes the images and a `manifest.json` with their offsets and SHA-256. The firmware's version is the first 12 characters of its source's hash. The binaries hold no secret: each board's go in its NVS image.

## Language

English by default, Spanish optional, as in the CMS. The **EN / ES** switch is in the sign-in and in the top bar, and the choice is remembered. It's hidden while a board is loading and in its result. What the board and `esptool` print stays in English.

The texts are in [`messages/en.json`](bluty_programmer/messages/en.json) and [`messages/es.json`](bluty_programmer/messages/es.json); a test fails when one is missing in either language or no longer used.

## Steps

1. **Sign in** with the technician's or super admin's account. **Remember my password** fills it in the next time; unticking it and signing in erases it.
2. **Device:** the contract, then a controller or an actuator. One with no network or no links can't be chosen: finish it in the CMS.
3. **Board and settings:** the USB port, and which chip answers on it. An `online` controller also asks for the broker and the certificates' folder (`docker/mosquitto/certs` by default); if its certificate doesn't exist there, `certs.sh client <id>` creates it when loading. An actuator starts from its gate's type in the CMS, vehicular (1000 ms) or pedestrian (3000 ms), which sets how long the relay closes; another type or duration can be chosen for this load. It also asks for the relay's active level. The CMS doesn't store the duration nor the level: check them on every load, only the data included.
4. **Load**, with the account's password again:
   - **Everything** erases the board and writes the firmware and the data.
   - **Only the data** writes the `nvs` partition and keeps the firmware.
5. **Result:** it reads the boot log and ticks what the board confirms (BLE, Wi-Fi, time, broker). An ESP-01 needs GPIO0 off GND and a new power-up first.

The broker proposed is this computer's IP on the controller's network. If that IP changes, load the data again.

## Monitor

**Monitor**, in the top bar, shows what a board prints: 115200 baud for the ESP32, 74880 for the ESP-01. It can pause the scrolling, clear, save the log to a file and restart the board (an ESP-01 only if its adapter wires the reset). Unplugging the board doesn't stop it: it goes on when the board is back. It lets go of the port before loading.

## Secrets

- The password is stored only if **Remember my password** is ticked, and only in the computer's keychain (macOS Keychain, Windows Credential Manager), for that server and account. Loading a board still asks for it. `~/.bluty-programmer.json` remembers the email, the language, the certificates' folder and the broker, if it isn't the proposed one.
- The NVS image holds the device's secrets: it's written to an owner-only temporary folder, deleted after flashing even when it fails.
- The data is checked by each board's own `tools/provision.py`, before anything on the board is erased.

## Code

| Module (`bluty_programmer/`) | What it does |
|---|---|
| `app.py`, `widgets.py` | The window. Slow work runs on threads and answers through a queue |
| `api.py`, `devices.py` | The CMS API and the device list |
| `boards.py`, `provisioning.py`, `flasher.py` | Built firmware, NVS image and certificate, esptool |
| `monitor.py` | The serial port and the boot checks |
| `settings.py`, `credentials.py` | Paths and what it remembers; the password, in the keychain |
| `i18n.py`, `messages/` | The texts in English and Spanish |

Tests, with no board or backend: `~/.venvs/bluty-programmer/bin/python -m unittest`. They aren't in CI yet.
