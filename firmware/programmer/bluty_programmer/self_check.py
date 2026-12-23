"""`bluty-programmer --self-check`: does everything short of a board and a server, to tell whether the
packaged program has all it needs inside. CI runs it on the .exe."""

import sys
import tempfile
import traceback
from pathlib import Path

GATE, DEVICE = "6f1c0000-0000-4000-8000-000000000001", "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab"
KEY = "A" * 43
NETWORK = {"ssid": "Caf\u00e9 self-check", "password": "self-check", "netmask": "255.255.255.0", "gateway": "192.168.1.1"}
DATA = {
    "controller": {"controllerId": DEVICE, "secret": KEY, "connectivity": "ble_only", "gateIds": [GATE],
                   "ipAddress": "192.168.1.10", "network": NETWORK,
                   "actuators": [{"actuatorId": DEVICE, "gateId": GATE, "ipAddress": "192.168.1.20", "localKey": KEY}]},
    "actuator": {"actuatorId": DEVICE, "ipAddress": "192.168.1.20", "network": NETWORK,
                 "controllers": [{"controllerId": DEVICE, "ipAddress": "192.168.1.10", "localKey": KEY}]},
}


def firmware():
    from . import boards

    return ", ".join(f"{kind} {boards.firmware(kind).version}" for kind in DATA)


def images():
    from . import provisioning

    with tempfile.TemporaryDirectory() as folder:
        for kind, data in DATA.items():
            image = Path(folder) / f"{kind}.bin"
            provisioning.build_image(kind, data, image)
            if "Caf\u00e9 self-check".encode() not in image.read_bytes():
                raise ValueError(f"the {kind}'s image doesn't have its data")
    return "both built"


def esptool():
    """Up to opening the port, so its files for each chip are loaded too."""
    from . import boards, flasher
    from .i18n import t

    lines = []
    flasher.esptool(["version"], lines.append)
    for board in boards.BOARDS.values():
        try:
            flasher.esptool(["--chip", board.esptool_chip, "--port", "bluty-no-such-port", "flash-id"], lines.append)
        except flasher.FlashError as error:
            if str(error) != t("flash.busy"):
                raise
    return lines[0]


def keychain():
    import keyring
    from keyring.backends import fail

    backend = keyring.get_keyring()
    if isinstance(backend, fail.Keyring):
        raise ValueError("no keychain to remember the password in")
    return type(backend).__module__


def window():
    from . import app, settings

    fonts = list(settings.FONTS.glob("PlusJakartaSans-*.ttf"))
    if not fonts:
        raise ValueError("the fonts are missing")
    # No account, so the keychain has nothing to answer.
    opened = app.App(remembered={"server": "http://self-check", "email": "", "broker": "", "certs": "", "language": "en"})
    opened.update()
    opened.destroy()
    return f"opened, {len(fonts)} fonts"


def run(checks=(firmware, images, esptool, keychain, window)):
    failed = 0
    for check in checks:
        try:
            result = f"ok: {check()}"
        except Exception:
            failed += 1
            result = f"FAILED\n{traceback.format_exc()}"
        if sys.stdout is not None:
            print(f"{check.__name__}: {result}", flush=True)
    return 1 if failed else 0
