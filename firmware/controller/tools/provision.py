"""Builds a controller's NVS image (ADR-0012): its id, secret and gates, from what the CMS shows.

Run with ESP-IDF's Python (it has nvs_partition_gen):

    python tools/provision.py --controller-id <id> --secret=<secret> --gate <gate id> [--gate ...] --output nvs.bin

(`--secret=` with the "=": a base64url secret may start with "-", which argparse would take for an option.)

then flash it to the `nvs` partition (firmware/README.md). The image holds the secret: keep it out of the repo.
"""

import argparse
import base64
import binascii
import csv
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


def _uuid(value, what):
    if not UUID.fullmatch(value.lower()):
        raise ValueError(f"the {what} must be a UUID like 3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab, got {value!r}")
    return value.lower()


def _key(secret):
    """The CMS sends the secret as unpadded base64url (43 characters); the key is the 32 decoded bytes."""
    key = b""
    # b64decode's altchars would also let the standard alphabet's + and / through.
    if BASE64URL.fullmatch(secret):
        try:
            key = base64.urlsafe_b64decode(secret + "=" * (-len(secret) % 4))
        except (binascii.Error, ValueError):
            pass
    if len(key) != KEY_SIZE:
        raise ValueError(f"the secret must be the CMS's base64url secret, {KEY_SIZE} bytes once decoded")
    return key


def csv_rows(controller_id, secret, gates):
    """The rows of the CSV that nvs_partition_gen turns into the image. Raises ValueError on bad input."""
    controller_id = _uuid(controller_id, "controller id")
    key = _key(secret)
    if not gates:
        raise ValueError("the controller needs at least one gate")
    if len(gates) > MAX_GATES:
        raise ValueError(f"a controller drives at most {MAX_GATES} gates, got {len(gates)}")
    gates = [_uuid(gate, "gate id") for gate in gates]
    if len(set(gates)) != len(gates):
        raise ValueError("a gate id is repeated")

    rows = [
        ["key", "type", "encoding", "value"],
        [NAMESPACE, "namespace", "", ""],
        ["controller_id", "data", "string", controller_id],
        ["secret", "data", "hex2bin", key.hex()],
        ["gate_count", "data", "u8", str(len(gates))],
    ]
    rows += [[f"gate{i}", "data", "string", gate] for i, gate in enumerate(gates)]
    return rows


def nvs_partition_size():
    """The size of the `nvs` partition in partitions.csv, so the image always fits it."""
    for line in PARTITIONS.read_text().splitlines():
        fields = [field.strip() for field in line.split(",")]
        if fields[0] == "nvs":
            return fields[4]
    raise ValueError(f"no nvs partition in {PARTITIONS}")


def main(argv=None):
    parser = argparse.ArgumentParser(description="Build a controller's NVS image from the CMS's data.")
    parser.add_argument("--controller-id", required=True, help="the controller's id, a UUID")
    parser.add_argument("--secret", required=True, help="the controller's secret as the CMS shows it")
    parser.add_argument("--gate", action="append", default=[], help="a gate id it drives (repeat, up to 8)")
    parser.add_argument("--output", required=True, help="the image to write, e.g. nvs.bin")
    args = parser.parse_args(argv)

    try:
        rows = csv_rows(args.controller_id, args.secret, args.gate)
    except ValueError as error:
        parser.error(str(error))

    # The CSV holds the secret: it only exists in a temporary folder while the image is built.
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "nvs.csv"
        with source.open("w", newline="") as file:
            csv.writer(file).writerows(rows)
        subprocess.run(
            [sys.executable, "-m", "esp_idf_nvs_partition_gen.nvs_partition_gen", "generate", str(source),
             args.output, nvs_partition_size()],
            check=True,
            stdout=subprocess.DEVNULL,
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
