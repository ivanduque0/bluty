"""Shows what the board prints, and reads its boot log to tell whether it started with its data."""

import re
import threading
import time

import serial
from serial.tools import list_ports

from .devices import CONTROLLER

ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
RETRY_SECONDS = 0.5
MAX_LINE = 4096


def ports():
    """USB serial ports first: a board is always one of those."""
    found = [port for port in list_ports.comports() if port.vid is not None]
    # Without a USB id (some drivers), show whatever isn't one of the Mac's own ports.
    found = found or [port for port in list_ports.comports()
                      if not re.search(r"Bluetooth|BLTH|debug-console|wlan-debug", port.device)]
    return sorted(port.device for port in found)


class Monitor:
    """Reads a port on its own thread. A board unplugged and plugged again is picked up on its own.

    `on_line(text)` and `on_state(state)`, with `connected`, `waiting` or `closed`, are called from that thread.
    """

    def __init__(self, on_line, on_state, open_port=serial.Serial):
        self._on_line = on_line
        self._on_state = on_state
        self._open_port = open_port
        self._thread = None
        self._stop = threading.Event()
        self._reset = threading.Event()

    @property
    def running(self):
        return self._thread is not None

    def start(self, port, baud, reset=False):
        self.stop()
        self._stop = threading.Event()
        self._reset = threading.Event()
        if reset:
            self._reset.set()
        self._thread = threading.Thread(target=self._run, args=(port, baud, self._stop, self._reset), daemon=True)
        self._thread.start()

    def stop(self):
        """Returns once the port is free, so esptool can take it."""
        if self._thread:
            self._stop.set()
            self._thread.join(timeout=3)
            self._thread = None

    def reset(self):
        self._reset.set()

    def _run(self, port, baud, stop, reset):
        state = None
        while not stop.is_set():
            try:
                with self._connect(port, baud) as link:
                    state = self._tell(state, "connected")
                    self._read(link, stop, reset)
            except (OSError, serial.SerialException):
                state = self._tell(state, "waiting")
                stop.wait(RETRY_SECONDS)
        self._tell(state, "closed")

    def _tell(self, before, state):
        if state != before:
            self._on_state(state)
        return state

    def _connect(self, port, baud):
        link = self._open_port()
        link.port, link.baudrate, link.timeout = port, baud, 0.1
        # Set before opening: otherwise opening the port can reset the board or leave it in the bootloader.
        link.dtr = link.rts = False
        link.open()
        return link

    def _read(self, link, stop, reset):
        pending, last = b"", time.monotonic()
        while not stop.is_set():
            if reset.is_set():
                reset.clear()
                link.dtr, link.rts = False, True  # EN low, GPIO0 high: a normal boot
                time.sleep(0.1)
                link.rts = False
            data = link.read(link.in_waiting or 1)
            if data:
                last = time.monotonic()
                *lines, pending = (pending + data).split(b"\n")
                for line in lines:
                    self._emit(line)
            # A line with no end yet still shows, after a moment of silence.
            if pending and (len(pending) > MAX_LINE or time.monotonic() - last > 0.5):
                self._emit(pending)
                pending = b""

    def _emit(self, raw):
        text = ANSI.sub("", raw.decode("utf-8", "replace")).rstrip()
        if text:
            self._on_line("".join(char if char.isprintable() or char == "\t" else "·" for char in text))


def level(line):
    """`error`, `warning` or `info`, from ESP-IDF's `E (123) tag: …`."""
    match = re.match(r"([EW]) \(", line)
    return {"E": "error", "W": "warning"}[match.group(1)] if match else "info"


class BootChecks:
    """What the firmware logs when it starts with good data (firmware/FLASHING.md)."""

    def __init__(self, kind, online=False):
        if kind == CONTROLLER:
            steps = [("bluetooth", r"Advertising as (\S+)"), ("wifi", r"Joined (.+)")]
            if online:
                steps += [("time", r"Time set by SNTP()"),
                          ("broker", r"Connected to \S+: online()")]
        else:
            steps = [("data", r"Actuator \S+: (\d+ controller\(s\))"), ("wifi", r"Joined (.+)")]
        self._steps = [(name, re.compile(pattern)) for name, pattern in steps]
        self.details = {}
        self.problem = None

    @property
    def names(self):
        return [name for name, _ in self._steps]

    @property
    def started(self):
        """The first check is the one that proves the board took its data; the rest depend on the site."""
        return self.names[0] in self.details

    @property
    def complete(self):
        return len(self.details) == len(self._steps)

    def feed(self, line):
        """Returns whether anything changed."""
        unprovisioned = re.search(r"Unprovisioned: (.+)", line)
        if unprovisioned:
            self.problem = unprovisioned.group(1)
            return True
        for name, pattern in self._steps:
            match = pattern.search(line)
            if match and name not in self.details:
                self.details[name] = match.group(1)
                return True
        return False
