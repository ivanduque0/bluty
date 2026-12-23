"""Talks to the board with esptool, in its own process so its output arrives as it's printed."""

import os
import re
import subprocess
import sys
from dataclasses import dataclass

from .boards import BOARDS, NVS_OFFSET
from .devices import ACTUATOR
from .i18n import t

WRITING = re.compile(r"Writing at (0x[0-9a-fA-F]+).*?([0-9]+(?:\.[0-9]+)?)\s*%")
ERASING = re.compile(r"Erasing flash|Flash will be erased")
ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")


class FlashError(Exception):
    """`touched`: the flash was already being changed, so the board needs loading again."""

    def __init__(self, message, touched=False):
        super().__init__(message)
        self.touched = touched


@dataclass(frozen=True)
class Detected:
    chip: str | None
    flash: str | None


def esptool(args, on_line, command=None):
    """Runs esptool and returns its output. Raises FlashError when it fails."""
    environment = {**os.environ, "PYTHONUNBUFFERED": "1", "NO_COLOR": "1", "COLUMNS": "200", "PYTHONIOENCODING": "utf-8"}
    process = subprocess.Popen([*(command or [sys.executable, "-m", "esptool"]), *args], stdout=subprocess.PIPE,
                               stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, text=True, encoding="utf-8",
                               errors="replace", env=environment)
    lines = []
    with process:
        # Universal newlines: a progress bar redrawn with \r arrives as lines too.
        for line in process.stdout:
            line = ANSI.sub("", line).rstrip()
            if line:
                lines.append(line)
                on_line(line)
    output = "\n".join(lines)
    if process.returncode:
        raise FlashError(explain(output), touched=bool(ERASING.search(output) or WRITING.search(output)))
    return output


def explain(output):
    if "Could not open" in output:
        return t("flash.busy")
    if "Failed to connect" in output or "No serial data received" in output:
        return t("flash.noAnswer")
    if "This chip is" in output or "Unexpected chip" in output:
        return t("flash.wrongBoard")
    errors = [line for line in output.splitlines() if "error" in line.lower()]
    return errors[-1] if errors else t("flash.failed")


def detect(port, kind, on_line=lambda line: None, run=esptool):
    """Which chip answers on the port. Writes nothing."""
    if kind == ACTUATOR:
        # Many ESP-01 adapters can't reset the board: stay in the ROM bootloader, so loading can connect again.
        args = ["--no-stub", "--after", "no-reset", "read-mac"]
    else:
        args = ["flash-id"]
    output = run(["--port", port, "--baud", "115200", *args], on_line)
    chip = re.search(r"Connected to (\S+) on|Detecting chip type\.*\s*(ESP\S+)", output)
    flash = re.search(r"Detected flash size:\s*(\S+)", output)
    return Detected((chip.group(1) or chip.group(2)) if chip else None, flash.group(1) if flash else None)


def flash(port, kind, nvs_image, firmware, on_line, on_progress=lambda fraction: None, run=esptool):
    """Writes the data and, with `firmware`, everything after erasing the board. Without it, only the data."""
    board = BOARDS[kind]
    images = [(NVS_OFFSET, nvs_image)]
    # Named chip: esptool refuses any other before touching it.
    args = ["--chip", board.esptool_chip, "--port", port, "--baud", str(board.flash_baud), "write-flash"]
    if firmware:
        images = sorted([*firmware.images, *images])
        args += ["--erase-all", "--flash-mode", firmware.mode, "--flash-freq", firmware.freq,
                 "--flash-size", firmware.size]
    for offset, path in images:
        args += [hex(offset), str(path)]

    sizes = [(offset, os.path.getsize(path)) for offset, path in images]
    total = sum(size for _, size in sizes)

    def follow(line):
        match = WRITING.search(line)
        if match:
            address, percent = int(match.group(1), 16), float(match.group(2))
            done = 0
            for offset, size in sizes:
                if address >= offset + size:
                    done += size
                elif address >= offset:
                    done += size * percent / 100
            on_progress(min(done / total, 1.0))
        on_line(line)

    run(args, follow)
    on_progress(1.0)
