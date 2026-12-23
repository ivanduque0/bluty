"""The two boards and their firmware, ready to flash in each project's dist/ folder (make_dist.py makes it)."""

import hashlib
import json
import struct
from dataclasses import dataclass
from pathlib import Path

from .devices import ACTUATOR, CONTROLLER
from .i18n import t
from .settings import FIRMWARE, FROZEN

# Both partition tables put `nvs`, with the provisioning, here (ADR-0012, ADR-0014).
NVS_OFFSET = 0x9000
# What a firmware is made from: a change in any of these makes its dist/ outdated.
SOURCES = ("CMakeLists.txt", "Makefile", "partitions.csv", "sdkconfig.defaults", "dependencies.lock", "main", "components")
SOURCE_TYPES = {".c", ".h", ".txt", ".mk", ".yml", ".csv", ".defaults", ".lock"}
APP_DESCRIPTION = struct.pack("<I", 0xABCD5432)


class FirmwareMissing(Exception):
    pass


@dataclass(frozen=True)
class Board:
    kind: str
    chip: str
    esptool_chip: str
    flash_baud: int
    monitor_baud: int


BOARDS = {
    CONTROLLER: Board(CONTROLLER, "ESP32", "esp32", 460800, 115200),
    # The ESP8266 SDK's console runs at 74880, the boot ROM's own speed.
    ACTUATOR: Board(ACTUATOR, "ESP8266", "esp8266", 115200, 74880),
}


@dataclass(frozen=True)
class Firmware:
    version: str  # empty when it can't be read
    built: str
    mode: str
    freq: str
    size: str
    images: tuple  # (offset, path)
    outdated: bool = False  # the source changed after it was made


def firmware(kind, folder=FIRMWARE):
    """The board's firmware, ready to flash. Raises FirmwareMissing when it isn't there or is damaged."""
    dist = Path(folder) / kind / "dist"
    make = f"python -m bluty_programmer.make_dist {kind}"
    try:
        manifest = json.loads((dist / "manifest.json").read_text(encoding="utf-8"))
        content = {image["offset"]: (dist / image["file"]).read_bytes() for image in manifest["images"]}
        intact = all(hashlib.sha256(content[image["offset"]]).hexdigest() == image["sha256"] for image in manifest["images"])
        images = tuple((int(image["offset"], 16), dist / image["file"]) for image in manifest["images"])
        flash = manifest["flash_mode"], manifest["flash_freq"], manifest["flash_size"]
        source = manifest["source"]
    except (OSError, ValueError, KeyError) as error:
        raise FirmwareMissing(t("firmware.missing", kind=kind, make=make)) from error
    if not intact:
        raise FirmwareMissing(t("firmware.damaged", kind=kind, make=make))
    # The app is the last image: the bootloader has a description of its own.
    version, built = _description(content[manifest["images"][-1]["offset"]])
    return Firmware(version, built, *flash, images, source_hash(kind, folder) not in (None, source))


def source_hash(kind, folder=FIRMWARE):
    """Identifies the firmware's source, or None when only the binaries are here."""
    if FROZEN:
        return None
    project = Path(folder) / kind
    files = [path for name in SOURCES for path in (project / name, *(project / name).rglob("*"))
             if path.is_file() and (path.suffix in SOURCE_TYPES or path.name == "Makefile")]
    if not files:
        return None
    digest = hashlib.sha256()
    for name, path in sorted((path.relative_to(project).as_posix(), path) for path in files):
        text = path.read_bytes().replace(b"\r\n", b"\n")  # git may change them on Windows
        digest.update(f"{name}\0{len(text)}\0".encode() + text)
    return digest.hexdigest()


def _description(app):
    """The version and date both SDKs embed in the app (esp_app_desc_t)."""
    start = app.find(APP_DESCRIPTION)
    if start < 0:
        return "", ""

    def text(offset, length):
        return app[start + offset:start + offset + length].split(b"\0")[0].decode("ascii", "replace")

    return text(16, 32), text(96, 16)
