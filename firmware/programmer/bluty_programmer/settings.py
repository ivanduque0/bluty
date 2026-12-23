"""What the program remembers between runs. Never a password: it can read the boards' secrets."""

import json
import os
import socket
from pathlib import Path

from dotenv import dotenv_values

from .i18n import DEFAULT, LANGUAGES

ROOT = Path(__file__).resolve().parents[3]
FIRMWARE = ROOT / "firmware"
CERTS_DIR = ROOT / "docker" / "mosquitto" / "certs"
ENV_FILE = FIRMWARE / "programmer" / ".env"
SETTINGS = Path.home() / ".bluty-programmer.json"
KEYS = ("email", "certs", "language")
DEFAULT_SERVER = "http://localhost:3000"


def load(path=SETTINGS, env_file=ENV_FILE):
    # Configuration, not something to type where the password goes: it could end up on another server.
    # A variable of the terminal wins over the file, as in the backend.
    configured = os.environ.get("BLUTY_API_URL") or dotenv_values(env_file).get("BLUTY_API_URL") or ""
    server = configured.strip().rstrip("/") or DEFAULT_SERVER
    values = {"server": server, "email": "", "broker": "", "certs": str(CERTS_DIR), "language": DEFAULT}
    try:
        saved = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        saved = {}
    if isinstance(saved, dict):
        values.update({key: saved[key] for key in KEYS if isinstance(saved.get(key), str)})
        # Only one someone wrote: the proposed one follows this computer's IP.
        if isinstance(saved.get("custom_broker"), str):
            values["broker"] = saved["custom_broker"]
        if values["language"] not in LANGUAGES:
            values["language"] = DEFAULT
    return values


def save(values, path=SETTINGS):
    """Best effort: not being able to remember a field isn't worth interrupting the person."""
    kept = {key: values[key] for key in KEYS if key in values} | {"custom_broker": values.get("broker", "")}
    try:
        path.write_text(json.dumps(kept, indent=2), encoding="utf-8")
    except OSError:
        pass


def local_broker(board_ip):
    """The local broker as the board reaches it: this computer's IP on the board's network, not on a VPN."""
    return f"mqtts://{_address_towards(board_ip)}:8883"


def _address_towards(ip):
    """The IP this computer would use to reach `ip`. Connecting a UDP socket sends nothing."""
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as probe:
        try:
            probe.connect((ip, 9))
            return probe.getsockname()[0]
        except OSError:
            return "localhost"
