"""Tests for provision.py. Run with ESP-IDF's Python: `python -m unittest` in this folder."""

import copy
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr
from pathlib import Path

import provision

# The firmware's host tests load nvs_fixture.bin, this script's output for nvs_fixture.json (default relay options).
FIXTURES = Path(__file__).parent.parent / "test" / "host" / "main" / "fixtures"
ACTUATOR_ID = "7d1e0000-0000-4000-8000-000000000001"
CONTROLLERS = ["3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab", "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ac"]
# Bytes 32..63 and 96..127 as the CMS sends pair keys: base64url, unpadded (43 characters).
KEYS = ["ICEiIyQlJicoKSorLC0uLzAxMjM0NTY3ODk6Ozw9Pj8", "YGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn8"]
# The CMS's actuator provisioning data (ADR-0014).
DATA = {
    "actuatorId": ACTUATOR_ID,
    "ipAddress": "192.168.10.20",
    "network": {
        "ssid": "bluty-test",
        "password": "test-password",
        "netmask": "255.255.255.0",
        "gateway": "192.168.10.1",
    },
    "controllers": [
        {"controllerId": CONTROLLERS[0], "ipAddress": "192.168.10.10", "localKey": KEYS[0]},
        {"controllerId": CONTROLLERS[1], "ipAddress": "192.168.10.11", "localKey": KEYS[1]},
    ],
}


def data(**changes):
    """A deep copy of DATA; a key like "network.ssid" or "controllers.0.ipAddress" is replaced (None removes it)."""
    result = copy.deepcopy(DATA)
    for path, value in changes.items():
        *parents, last = path.split(".")
        target = result
        for part in parents:
            target = target[int(part)] if isinstance(target, list) else target[part]
        last = int(last) if isinstance(target, list) else last
        if value is None:
            del target[last]
        else:
            target[last] = value
    return result


class FakeStdin(io.StringIO):
    def __init__(self, text="", tty=False):
        super().__init__(text)
        self.tty = tty

    def isatty(self):
        return self.tty


def run(*args, stdin=""):
    """Runs the command line with `stdin` piped in; returns (exit code, stderr)."""
    stderr = io.StringIO()
    source = stdin if isinstance(stdin, FakeStdin) else FakeStdin(stdin)
    with redirect_stderr(stderr):
        try:
            code = provision.main(list(args), stdin=source)
        except SystemExit as exit:
            code = exit.code
    return code, stderr.getvalue()


def read_nvs(image):
    """Decodes a single-page NVS image (format version 2) into {key: value}: what nvs_flash reads back."""
    page = image[:4096]
    assert page[0:4] == b"\xfe\xff\xff\xff", "the first page is active"
    assert page[8] == 0xFE, "NVS format version 2"
    values, entry = {}, 0
    states = int.from_bytes(page[32:64], "little")
    while entry < 126 and (states >> (entry * 2)) & 3 == 2:  # written
        item = page[64 + entry * 32:64 + (entry + 1) * 32]
        kind, span = item[1], item[2]
        key = item[8:24].split(b"\0")[0].decode()
        if kind in (0x01, 0x02, 0x04):  # u8, u16, u32
            values[key] = int.from_bytes(item[24:24 + {1: 1, 2: 2, 4: 4}[kind]], "little")
        elif kind in (0x21, 0x42):  # string, blob data
            size = int.from_bytes(item[24:26], "little")
            payload = page[64 + (entry + 1) * 32:64 + (entry + 1) * 32 + size]
            values[key] = payload[:-1].decode() if kind == 0x21 else payload
        entry += span
    return values


class CsvTest(unittest.TestCase):
    def test_the_rows_nvs_partition_gen_reads(self):
        self.assertEqual(
            provision.csv_rows(DATA),
            [
                ["key", "type", "encoding", "value"],
                ["bluty", "namespace", "", ""],
                ["actuator_id", "data", "string", ACTUATOR_ID],
                ["wifi_ssid", "data", "string", "bluty-test"],
                ["wifi_pass", "data", "string", "test-password"],
                ["ip", "data", "string", "192.168.10.20"],
                ["netmask", "data", "string", "255.255.255.0"],
                ["gateway", "data", "string", "192.168.10.1"],
                ["ctrl_count", "data", "u8", "2"],
                ["ctrl0_ip", "data", "string", "192.168.10.10"],
                ["ctrl0_key", "data", "hex2bin", bytes(range(32, 64)).hex()],
                ["ctrl1_ip", "data", "string", "192.168.10.11"],
                ["ctrl1_key", "data", "hex2bin", bytes(range(96, 128)).hex()],
                ["pulse_ms", "data", "u16", "1000"],
                ["relay_act_low", "data", "u8", "1"],
            ],
        )

    def test_the_pulse_and_the_relay_level_come_from_the_options(self):
        rows = provision.csv_rows(DATA, pulse_ms=250, relay_active_low=False)
        self.assertEqual(rows[-2:], [["pulse_ms", "data", "u16", "250"], ["relay_act_low", "data", "u8", "0"]])

    def test_the_actuator_id_is_written_in_lower_case(self):
        self.assertEqual(provision.csv_rows(data(actuatorId=ACTUATOR_ID.upper()))[2][3], ACTUATOR_ID)

    def test_a_padded_key_is_the_same_key(self):
        rows = provision.csv_rows(data(**{"controllers.0.localKey": KEYS[0] + "="}))
        self.assertEqual(rows[10][3], bytes(range(32, 64)).hex())

    def test_unknown_fields_are_ignored(self):
        extra = data(name="Main gate", **{"network.name": "Building", "controllers.0.name": "Lobby"})
        self.assertEqual(provision.csv_rows(extra), provision.csv_rows(DATA))

    def test_every_nvs_key_fits_the_15_characters_nvs_allows(self):
        for row in provision.csv_rows(DATA):
            self.assertLessEqual(len(row[0]), 15, row[0])


class ValidationTest(unittest.TestCase):
    def assert_rejected(self, message, value, **options):
        with self.assertRaises(ValueError) as raised:
            provision.csv_rows(value, **options)
        self.assertIn(message, str(raised.exception))

    def test_the_data_must_be_an_object_with_every_field(self):
        self.assert_rejected("a JSON object", [])
        for field in ["actuatorId", "ipAddress", "network", "network.ssid", "network.password", "network.netmask",
                      "network.gateway", "controllers", "controllers.0.controllerId", "controllers.0.ipAddress",
                      "controllers.0.localKey"]:
            self.assert_rejected(field.split(".")[-1], data(**{field: None}))
        self.assert_rejected("actuatorId", data(actuatorId=7))
        self.assert_rejected("controllers", data(controllers={}))

    def test_the_actuator_id_must_be_a_uuid(self):
        for bad in ["", "7d1e0000", ACTUATOR_ID + "0", ACTUATOR_ID.replace("-", ""), ACTUATOR_ID + "\n"]:
            self.assert_rejected("actuator id", data(actuatorId=bad))

    def test_one_to_eight_controllers_each_a_uuid_and_no_repeats(self):
        self.assert_rejected("at least one controller", data(controllers=[]))
        many = [{"controllerId": f"3f2a9c1d-4e5b-4c6d-8e7f-00000000000{i}", "ipAddress": f"192.168.10.{30 + i}",
                 "localKey": KEYS[0]} for i in range(9)]
        self.assert_rejected("at most 8 controllers", data(controllers=many))
        self.assert_rejected("controller id", data(**{"controllers.1.controllerId": "c2"}))
        self.assert_rejected("repeated", data(**{"controllers.1.controllerId": CONTROLLERS[0].upper()}))
        self.assertEqual(len(provision.csv_rows(data(controllers=many[:8]))), 11 + 8 * 2)

    def test_two_controllers_at_the_same_ip_are_refused_as_the_firmware_refuses_them(self):
        same_ip = data(**{"controllers.1.ipAddress": DATA["controllers"][0]["ipAddress"]})
        self.assert_rejected(f"IP {DATA['controllers'][0]['ipAddress']} is repeated", same_ip)

    def test_each_local_key_must_decode_to_32_bytes(self):
        for bad in ["", KEYS[1][:-1], KEYS[1] + "AA", KEYS[1].replace("Y", "+", 1), KEYS[1].replace("Y", "*", 1)]:
            self.assert_rejected(f"local key of controller {CONTROLLERS[1]}", data(**{"controllers.1.localKey": bad}))

    def test_the_ssid_is_1_to_32_bytes(self):
        for bad in ["", "x" * 33, "ñ" * 17, "two\nlines"]:
            self.assert_rejected("SSID", data(**{"network.ssid": bad}))
        self.assertEqual(provision.csv_rows(data(**{"network.ssid": "x" * 32}))[3][3], "x" * 32)

    def test_the_wifi_password_is_8_to_63_printable_ascii_characters(self):
        for bad in ["short12", "x" * 64, "contraseña-wifi", "tab\there12", "password\n"]:
            self.assert_rejected("Wi-Fi password", data(**{"network.password": bad}))
        for good in ["12345678", "x" * 63, ' a, "quoted" one ']:
            self.assertEqual(provision.csv_rows(data(**{"network.password": good}))[4][3], good)

    def test_addresses_must_be_ipv4(self):
        for field in ["ipAddress", "network.gateway", "controllers.0.ipAddress"]:
            for bad in ["", "192.168.10", "192.168.10.256", "192.168.010.20", "fe80::1", " 192.168.10.30"]:
                self.assert_rejected("IPv4", data(**{field: bad}))

    def test_the_netmask_is_contiguous_and_at_least_a_slash_8(self):
        for bad in ["255.0.255.0", "0.0.0.255", "255.255.255.1", "254.0.0.0", "0.0.0.0", "nope"]:
            self.assert_rejected("netmask", data(**{"network.netmask": bad}))
        wide = data(**{"network.netmask": "255.0.0.0", "ipAddress": "192.1.2.3"})
        self.assertEqual(provision.csv_rows(wide)[6][3], "255.0.0.0")

    def test_the_gateway_is_a_host_of_the_network(self):
        self.assert_rejected("gateway", data(**{"network.gateway": "192.168.10.0"}))
        self.assert_rejected("gateway", data(**{"network.gateway": "192.168.10.255"}))

    def test_every_ip_is_a_host_of_the_network_and_not_the_gateway(self):
        for field, what in [("ipAddress", "actuator's IP"), ("controllers.1.ipAddress", f"IP of controller {CONTROLLERS[1]}")]:
            for bad in ["192.168.11.20", "192.168.10.0", "192.168.10.255", "192.168.10.1"]:
                self.assert_rejected(what, data(**{field: bad}))

    def test_the_pulse_is_100_to_10000_ms(self):
        for bad in [99, 10001, 0, -1]:
            self.assert_rejected("pulse", DATA, pulse_ms=bad)
        for good in [100, 10000]:
            self.assertEqual(provision.csv_rows(DATA, pulse_ms=good)[-2][3], str(good))


class CommandLineTest(unittest.TestCase):
    def test_an_image_the_generator_can_not_write_exits_with_2_one_line_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            not_a_folder = Path(folder) / "file"
            not_a_folder.write_text("")
            for output, message in [(Path(folder) / "nvs.img", ".bin"), (not_a_folder / "nvs.bin", "couldn't write")]:
                code, stderr = run("--output", str(output), stdin=json.dumps(DATA))

                self.assertEqual(code, 2, stderr)
                self.assertIn(message, stderr)
                self.assertEqual(len(stderr.strip().splitlines()), 1, stderr)
                self.assertFalse(output.exists())

    def test_an_ssid_with_accents_does_not_depend_on_the_system_encoding(self):
        """The generator reads UTF-8, and Windows would write something else: opening without an encoding fails here."""
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            result = subprocess.run(
                [sys.executable, "-X", "warn_default_encoding", "-W", "error::EncodingWarning", provision.__file__,
                 "--output", str(output)],
                input=json.dumps(data(**{"network.ssid": "Edificio Peñón"})), capture_output=True, encoding="utf-8")
            self.assertEqual((result.returncode, result.stderr), (0, ""))
            self.assertIn("Edificio Peñón".encode(), output.read_bytes())

    def test_reads_the_data_from_stdin_and_writes_the_image_at_the_size_of_the_nvs_partition(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, _ = run("--output", str(output), stdin=json.dumps(DATA, indent=2))

            self.assertEqual(code, 0)
            self.assertEqual(output.stat().st_size, 0x6000)
            self.assertEqual(sorted(os.listdir(folder)), ["nvs.bin"], "no CSV with the keys left behind")
            self.assertEqual(
                read_nvs(output.read_bytes()),
                {
                    "bluty": 1,
                    "actuator_id": ACTUATOR_ID,
                    "wifi_ssid": "bluty-test",
                    "wifi_pass": "test-password",
                    "ip": "192.168.10.20",
                    "netmask": "255.255.255.0",
                    "gateway": "192.168.10.1",
                    "ctrl_count": 2,
                    "ctrl0_ip": "192.168.10.10",
                    "ctrl0_key": bytes(range(32, 64)),
                    "ctrl1_ip": "192.168.10.11",
                    "ctrl1_key": bytes(range(96, 128)),
                    "pulse_ms": 1000,
                    "relay_act_low": 1,
                },
            )

    def test_reads_the_data_from_a_file_with_data_and_takes_the_relay_options(self):
        with tempfile.TemporaryDirectory() as folder:
            source = Path(folder) / "actuator.json"
            source.write_text(json.dumps(DATA))
            output = Path(folder) / "nvs.bin"
            code, _ = run("--data", str(source), "--pulse-ms", "500", "--relay-active-high", "--output", str(output),
                          stdin=FakeStdin(tty=True))

            self.assertEqual(code, 0)
            values = read_nvs(output.read_bytes())
            self.assertEqual((values["pulse_ms"], values["relay_act_low"]), (500, 0))

    def test_bad_data_exits_with_2_one_line_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, stderr = run("--output", str(output), stdin=json.dumps(data(actuatorId="nope")))

            self.assertEqual(code, 2)
            self.assertEqual(stderr.count("\n"), 1, stderr)
            self.assertIn("actuator id", stderr)
            self.assertFalse(output.exists())

    def test_a_pulse_out_of_range_exits_with_2_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, stderr = run("--pulse-ms", "50", "--output", str(output), stdin=json.dumps(DATA))

            self.assertEqual(code, 2)
            self.assertIn("pulse", stderr)
            self.assertFalse(output.exists())

    def test_what_isnt_json_exits_with_2_and_writes_nothing(self):
        for text in ["", "192.168.10.20", '{"actuatorId": ']:
            with tempfile.TemporaryDirectory() as folder:
                output = Path(folder) / "nvs.bin"
                code, stderr = run("--output", str(output), stdin=text)

                self.assertEqual(code, 2)
                self.assertIn("isn't the CMS's provisioning data", stderr)
                self.assertFalse(output.exists())

    def test_a_missing_data_file_exits_with_2(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, stderr = run("--data", str(Path(folder) / "none.json"), "--output", str(output))

            self.assertEqual(code, 2)
            self.assertIn("none.json", stderr)
            self.assertFalse(output.exists())

    def test_without_data_or_a_pipe_it_says_how_to_pass_the_data(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, stderr = run("--output", str(output), stdin=FakeStdin(tty=True))

            self.assertEqual(code, 2)
            self.assertIn("pbpaste | python tools/provision.py", stderr)
            self.assertFalse(output.exists())

    def test_the_host_tests_fixture_is_this_script_output(self):
        """The firmware's tests load this image: regenerating it from its JSON gives the same bytes."""
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, _ = run("--data", str(FIXTURES / "nvs_fixture.json"), "--output", str(output),
                          stdin=FakeStdin(tty=True))

            self.assertEqual(code, 0)
            self.assertEqual(output.read_bytes(), (FIXTURES / "nvs_fixture.bin").read_bytes())


if __name__ == "__main__":
    unittest.main()
