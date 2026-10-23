"""Builds a controller's NVS image (ADR-0012, ADR-0014) from the provisioning data the CMS copies as JSON.

Run with ESP-IDF's Python (it has nvs_partition_gen), after "Copiar datos" in the CMS:

    pbpaste | python tools/provision.py --output ~/nvs.bin

(`pbpaste` is macOS; on Linux, `xclip -selection clipboard -o`; or save the data to a file and pass
`--data <file>`.) The data never goes through the command line, so no secret ends up in the shell's
history. Then flash the image to the `nvs` partition (firmware/FLASHING.md). It holds the secret, the
Wi-Fi password and the pair keys: keep it out of the repo.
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
MAX_GATES = 8
KEY_SIZE = 32
PARTITIONS = Path(__file__).resolve().parent.parent / "partitions.csv"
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
    """The Wi-Fi settings and the device's IP, checked as the backend does (ADR-0014). Returns the CSV rows."""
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


def csv_rows(data):
    """The rows of the CSV that nvs_partition_gen turns into the image. Raises ValueError on bad input."""
    if not isinstance(data, dict):
        raise ValueError("the data must be a JSON object, as the CMS copies it")
    controller_id = _uuid(_field(data, "controllerId", str), "controller id")
    key = _key(_field(data, "secret", str), "secret")
    gate_ids = _field(data, "gateIds", list)
    actuators = _field(data, "actuators", list)
    network_rows, device_ip = network_settings(data, "controller's IP")

    if not gate_ids:
        raise ValueError("the controller needs at least one gate")
    if len(gate_ids) > MAX_GATES:
        raise ValueError(f"a controller drives at most {MAX_GATES} gates, got {len(gate_ids)}")
    gates = [_uuid(gate if isinstance(gate, str) else repr(gate), "gate id") for gate in gate_ids]
    if len(set(gates)) != len(gates):
        raise ValueError("a gate id is repeated")

    by_gate = {}
    for actuator in actuators:
        gate = _uuid(_field(actuator, "gateId", str, "an actuator"), "actuator's gate id")
        if gate in by_gate:
            raise ValueError(f"gate {gate} has more than one actuator")
        if gate not in gates:
            raise ValueError(f"an actuator drives gate {gate}, which isn't in gateIds")
        by_gate[gate] = actuator
    rows = [
        ["key", "type", "encoding", "value"],
        [NAMESPACE, "namespace", "", ""],
        ["controller_id", "data", "string", controller_id],
        ["secret", "data", "hex2bin", key.hex()],
        *network_rows,
        ["gate_count", "data", "u8", str(len(gates))],
    ]
    for i, gate in enumerate(gates):
        if gate not in by_gate:
            raise ValueError(f"gate {gate} has no actuator")
        actuator = by_gate[gate]
        ip = device_ip(_field(actuator, "ipAddress", str, f"the actuator of gate {gate}"), f"IP of gate {gate}'s actuator")
        pair_key = _key(_field(actuator, "localKey", str, f"the actuator of gate {gate}"), f"local key of gate {gate}")
        rows += [
            [f"gate{i}", "data", "string", gate],
            [f"gate{i}_ip", "data", "string", ip],
            [f"gate{i}_key", "data", "hex2bin", pair_key.hex()],
        ]
    return rows


def nvs_partition_size():
    """The size of the `nvs` partition in partitions.csv, so the image always fits it."""
    for line in PARTITIONS.read_text().splitlines():
        fields = [field.strip() for field in line.split(",")]
        if fields[0] == "nvs":
            return fields[4]
    raise ValueError(f"no nvs partition in {PARTITIONS}")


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
        description="Build a controller's NVS image from the provisioning data the CMS copies as JSON.",
        epilog=f"Example: {USAGE_HINT}",
    )
    parser.add_argument("--data", help="a file with the CMS's JSON (default: read it from stdin)")
    parser.add_argument("--output", required=True, help="the image to write, e.g. ~/nvs.bin")
    args = parser.parse_args(argv)

    output = Path(args.output).expanduser()
    try:
        rows = csv_rows(read_data(args.data, stdin or sys.stdin))
        if output.suffix != ".bin":
            raise ValueError(f"the image must be a .bin file, e.g. ~/nvs.bin, got {args.output!r}")
    except ValueError as error:
        print(f"{parser.prog}: error: {error}", file=sys.stderr)
        return 2

    # The CSV holds the secrets: it only exists in a temporary folder while the image is built.
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "nvs.csv"
        with source.open("w", newline="") as file:
            csv.writer(file).writerows(rows)
        generated = subprocess.run(
            [sys.executable, "-m", "esp_idf_nvs_partition_gen.nvs_partition_gen", "generate", str(source),
             str(output), nvs_partition_size()],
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
