"""Builds an actuator's NVS image (ADR-0014) from the provisioning data the CMS copies as JSON.

Run with a Python that has ESP-IDF's NVS generator (esp-idf-nvs-partition-gen 0.1.9: ESP-IDF v6.1's, also
installed in the ESP8266 SDK's venv; ESP8266_RTOS_SDK v3.4's nvs_flash reads its images: same format,
version 2), after "Copiar datos" in the CMS:

    pbpaste | python tools/provision.py --output ~/nvs.bin [--pulse-ms 1000] [--relay-active-high]

(`pbpaste` is macOS; on Linux, `xclip -selection clipboard -o`; or save the data to a file and pass
`--data <file>`.) The data never goes through the command line, so no key ends up in the shell's
history. Then flash the image to the `nvs` partition (firmware/FLASHING.md). It holds the Wi-Fi
password and the pair keys: keep it out of the repo.
"""

import argparse
import base64
import binascii
import csv
import ipaddress
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

NAMESPACE = "bluty"
MAX_CONTROLLERS = 8
KEY_SIZE = 32
# The `nvs` partition of ESP8266_RTOS_SDK v3.4's default table (components/partition_table/
# partitions_singleapp.csv, CONFIG_PARTITION_TABLE_SINGLE_APP): offset 0x9000, size 0x6000.
NVS_OFFSET = "0x9000"
NVS_SIZE = "0x6000"
PULSE_MS = (100, 10000)
DEFAULT_PULSE_MS = 1000
# Used with fullmatch: a $ anchor would also let a trailing newline through.
BASE64URL = re.compile(r"[A-Za-z0-9_-]+=*")
UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")
WIFI_PASSWORD = re.compile(r"[\x20-\x7E]{8,63}")
IPV4 = re.compile(r"(0|[1-9][0-9]{0,2})(\.(0|[1-9][0-9]{0,2})){3}")
USAGE_HINT = "pbpaste | python tools/provision.py --output ~/nvs.bin, or --data <file>"


def _field(data, name, kind, where="the data"):
    if not isinstance(data, dict) or name not in data:
        raise ValueError(f"{where} has no {name}")
    value = data[name]
    if not isinstance(value, kind):
        raise ValueError(f"{name} in {where} must be a {'list' if kind is list else 'JSON object' if kind is dict else 'string'}")
    return value


def _uuid(value, what):
    if not UUID.fullmatch(value.lower()):
        raise ValueError(f"the {what} must be a UUID like 3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab, got {value!r}")
    return value.lower()


def _key(value, what):
    """The CMS sends keys as unpadded base64url (43 characters); the key is the 32 decoded bytes."""
    key = b""
    # b64decode's altchars would also let the standard alphabet's + and / through.
    if BASE64URL.fullmatch(value):
        try:
            key = base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))
        except (binascii.Error, ValueError):
            pass
    if len(key) != KEY_SIZE:
        raise ValueError(f"the {what} must be the CMS's base64url key, {KEY_SIZE} bytes once decoded")
    return key


def _ipv4(value, what):
    if not IPV4.fullmatch(value):
        raise ValueError(f"the {what} must be an IPv4 address like 192.168.1.10, got {value!r}")
    try:
        return ipaddress.IPv4Address(value)
    except ipaddress.AddressValueError:
        raise ValueError(f"the {what} must be an IPv4 address like 192.168.1.10, got {value!r}") from None


def network_settings(data, ip_what):
    """The Wi-Fi settings and the device's IP, checked as the backend does (ADR-0014).

    Returns the CSV rows and a function that checks another device's IP on the same network.
    """
    network = _field(data, "network", dict)
    ssid = _field(network, "ssid", str, "network")
    password = _field(network, "password", str, "network")
    netmask = _field(network, "netmask", str, "network")
    gateway = _field(network, "gateway", str, "network")
    ip = _field(data, "ipAddress", str)

    if not 1 <= len(ssid.encode()) <= 32 or any(ord(char) < 0x20 or ord(char) == 0x7F for char in ssid):
        raise ValueError("the network's SSID must be 1 to 32 bytes, without control characters")
    if not WIFI_PASSWORD.fullmatch(password):
        raise ValueError("the network's Wi-Fi password must be 8 to 63 printable ASCII characters")
    mask = int(_ipv4(netmask, "netmask"))
    hosts = ~mask & 0xFFFFFFFF
    if hosts & (hosts + 1) or hosts > 0x00FFFFFF:
        raise ValueError(f"the netmask must be contiguous and at least a /8 (like 255.255.255.0), got {netmask!r}")
    lan = ipaddress.IPv4Network((int(_ipv4(gateway, "gateway")) & mask, 32 - hosts.bit_length()))

    def host(address, what):
        if address not in lan or address in (lan.network_address, lan.broadcast_address):
            raise ValueError(f"the {what} must be a host of the network {lan}, got {str(address)!r}")
        return address

    host(_ipv4(gateway, "gateway"), "gateway")

    def device_ip(value, what):
        address = host(_ipv4(value, what), what)
        if str(address) == gateway:
            raise ValueError(f"the {what} can't be the network's gateway, {gateway}")
        return str(address)

    rows = [
        ["wifi_ssid", "data", "string", ssid],
        ["wifi_pass", "data", "string", password],
        ["ip", "data", "string", device_ip(ip, ip_what)],
        ["netmask", "data", "string", netmask],
        ["gateway", "data", "string", gateway],
    ]
    return rows, device_ip


def csv_rows(data, pulse_ms=DEFAULT_PULSE_MS, relay_active_low=True):
    """The rows of the CSV that nvs_partition_gen turns into the image. Raises ValueError on bad input."""
    if not isinstance(data, dict):
        raise ValueError("the data must be a JSON object, as the CMS copies it")
    actuator_id = _uuid(_field(data, "actuatorId", str), "actuator id")
    controllers = _field(data, "controllers", list)
    network_rows, device_ip = network_settings(data, "actuator's IP")

    if not controllers:
        raise ValueError("the actuator needs at least one controller: link one in the CMS first")
    if len(controllers) > MAX_CONTROLLERS:
        raise ValueError(f"an actuator is driven by at most {MAX_CONTROLLERS} controllers, got {len(controllers)}")
    if not PULSE_MS[0] <= pulse_ms <= PULSE_MS[1]:
        raise ValueError(f"the relay pulse must be {PULSE_MS[0]} to {PULSE_MS[1]} ms, got {pulse_ms}")

    rows = [
        ["key", "type", "encoding", "value"],
        [NAMESPACE, "namespace", "", ""],
        ["actuator_id", "data", "string", actuator_id],
        *network_rows,
        ["ctrl_count", "data", "u8", str(len(controllers))],
    ]
    seen = set()
    ips = set()
    for i, controller in enumerate(controllers):
        controller_id = _uuid(_field(controller, "controllerId", str, "a controller"), "controller id")
        if controller_id in seen:
            raise ValueError(f"controller {controller_id} is repeated")
        seen.add(controller_id)
        where = f"controller {controller_id}"
        ip = device_ip(_field(controller, "ipAddress", str, where), f"IP of controller {controller_id}")
        # The actuator tells its controllers apart by their IP, so the firmware refuses a repeated one.
        if ip in ips:
            raise ValueError(f"controller IP {ip} is repeated")
        ips.add(ip)
        key = _key(_field(controller, "localKey", str, where), f"local key of controller {controller_id}")
        rows += [
            [f"ctrl{i}_ip", "data", "string", ip],
            [f"ctrl{i}_key", "data", "hex2bin", key.hex()],
        ]
    # NVS keys are at most 15 characters, so ADR-0014's relay_active_low is stored as relay_act_low.
    rows += [
        ["pulse_ms", "data", "u16", str(pulse_ms)],
        ["relay_act_low", "data", "u8", "1" if relay_active_low else "0"],
    ]
    return rows


def read_data(path, stdin):
    """The CMS's JSON, from --data or piped into stdin. Raises ValueError when there's none or it isn't JSON."""
    if path:
        try:
            text = Path(path).read_text(encoding="utf-8")
        except OSError as error:
            raise ValueError(f"can't read {path}: {error.strerror}") from None
    elif stdin.isatty():
        raise ValueError(f"no data: copy it in the CMS (\"Copiar datos\"), then run {USAGE_HINT}")
    else:
        text = stdin.read()
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        raise ValueError("the input isn't the CMS's provisioning data: copy it again with \"Copiar datos\"") from None


def main(argv=None, stdin=None):
    parser = argparse.ArgumentParser(
        prog="provision.py",
        description="Build an actuator's NVS image from the provisioning data the CMS copies as JSON.",
        epilog=f"Example: {USAGE_HINT}",
    )
    parser.add_argument("--data", help="a file with the CMS's JSON (default: read it from stdin)")
    parser.add_argument("--output", required=True, help="the image to write, e.g. ~/nvs.bin")
    parser.add_argument("--pulse-ms", type=int, default=DEFAULT_PULSE_MS,
                        help=f"how long the relay closes, {PULSE_MS[0]} to {PULSE_MS[1]} ms (default {DEFAULT_PULSE_MS})")
    parser.add_argument("--relay-active-high", action="store_true",
                        help="the relay module closes with GPIO0 high (default: low, as most ESP-01 relay modules)")
    args = parser.parse_args(argv)

    output = Path(args.output).expanduser()
    try:
        rows = csv_rows(read_data(args.data, stdin or sys.stdin), args.pulse_ms, not args.relay_active_high)
        if output.suffix != ".bin":
            raise ValueError(f"the image must be a .bin file, e.g. ~/nvs.bin, got {args.output!r}")
    except ValueError as error:
        print(f"{parser.prog}: error: {error}", file=sys.stderr)
        return 2

    # The CSV holds the keys: it only exists in a temporary folder while the image is built.
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "nvs.csv"
        with source.open("w", newline="", encoding="utf-8") as file:  # as the generator reads it
            csv.writer(file).writerows(rows)
        generated = subprocess.run(
            [sys.executable, "-m", "esp_idf_nvs_partition_gen.nvs_partition_gen", "generate", str(source),
             str(output), NVS_SIZE],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    if generated.returncode != 0:
        # Nothing half-written is left behind.
        if output.is_file():
            output.unlink()
        print(f"{parser.prog}: error: couldn't write the image to {output}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
