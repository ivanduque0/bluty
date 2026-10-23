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

FIXTURES = Path(__file__).parent.parent / "test" / "host" / "main" / "fixtures"
# The CMS's provisioning data for the host tests' controller: secret = bytes 0..31, gate keys 32..63 and 64..95.
DATA = json.loads((FIXTURES / "nvs_fixture.json").read_text())
CONTROLLER_ID = DATA["controllerId"]
SECRET = DATA["secret"]
GATES = DATA["gateIds"]


def data(**changes):
    """A deep copy of DATA; a key like "network.ssid" or "actuators.0.ipAddress" is replaced (None removes it)."""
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


class CsvTest(unittest.TestCase):
    def test_the_rows_nvs_partition_gen_reads(self):
        self.assertEqual(
            provision.csv_rows(DATA),
            [
                ["key", "type", "encoding", "value"],
                ["bluty", "namespace", "", ""],
                ["controller_id", "data", "string", CONTROLLER_ID],
                ["secret", "data", "hex2bin", bytes(range(32)).hex()],
                ["wifi_ssid", "data", "string", "bluty-test"],
                ["wifi_pass", "data", "string", "test-password"],
                ["ip", "data", "string", "192.168.10.10"],
                ["netmask", "data", "string", "255.255.255.0"],
                ["gateway", "data", "string", "192.168.10.1"],
                ["gate_count", "data", "u8", "2"],
                ["gate0", "data", "string", GATES[0]],
                ["gate0_ip", "data", "string", "192.168.10.20"],
                ["gate0_key", "data", "hex2bin", bytes(range(32, 64)).hex()],
                ["gate1", "data", "string", GATES[1]],
                ["gate1_ip", "data", "string", "192.168.10.21"],
                ["gate1_key", "data", "hex2bin", bytes(range(64, 96)).hex()],
            ],
        )

    def test_each_gate_gets_its_own_actuator_whatever_the_order(self):
        rows = provision.csv_rows(data(actuators=list(reversed(DATA["actuators"]))))
        self.assertEqual(rows, provision.csv_rows(DATA))

    def test_ids_are_written_in_lower_case_as_the_app_sends_them(self):
        rows = provision.csv_rows(data(**{
            "controllerId": CONTROLLER_ID.upper(),
            "gateIds": [gate.upper() for gate in GATES],
            "actuators.1.gateId": GATES[1].upper(),
        }))
        self.assertEqual(rows[2][3], CONTROLLER_ID)
        self.assertEqual(rows[10][3], GATES[0])
        self.assertEqual(rows[13][3], GATES[1])
        self.assertEqual(rows[14][3], "192.168.10.21")

    def test_a_padded_secret_is_the_same_key(self):
        self.assertEqual(provision.csv_rows(data(secret=SECRET + "="))[3][3], bytes(range(32)).hex())

    def test_unknown_fields_are_ignored(self):
        extra = data(name="Lobby", **{"network.name": "Building", "actuators.0.gateName": "Main"})
        self.assertEqual(provision.csv_rows(extra), provision.csv_rows(DATA))


class ValidationTest(unittest.TestCase):
    def assert_rejected(self, message, value):
        with self.assertRaises(ValueError) as raised:
            provision.csv_rows(value)
        self.assertIn(message, str(raised.exception))

    def test_the_data_must_be_an_object_with_every_field(self):
        self.assert_rejected("a JSON object", [])
        for field in ["controllerId", "secret", "gateIds", "ipAddress", "network", "network.ssid", "network.password",
                      "network.netmask", "network.gateway", "actuators", "actuators.0.gateId",
                      "actuators.0.ipAddress", "actuators.0.localKey"]:
            self.assert_rejected(field.split(".")[-1], data(**{field: None}))
        self.assert_rejected("controllerId", data(controllerId=7))
        self.assert_rejected("gateIds", data(gateIds="g1"))
        self.assert_rejected("network", data(network=[]))
        self.assert_rejected("actuators", data(actuators={}))

    def test_the_controller_id_must_be_a_uuid(self):
        for bad in ["", "3f2a9c1d", CONTROLLER_ID + "0", CONTROLLER_ID.replace("-", ""), "{" + CONTROLLER_ID + "}",
                    CONTROLLER_ID + "\n"]:
            self.assert_rejected("controller id", data(controllerId=bad))

    def test_the_secret_must_decode_to_32_bytes(self):
        for bad in ["", SECRET[:-1], SECRET + "AA", SECRET.replace("A", "+", 1), SECRET.replace("A", "*", 1),
                    SECRET + "\n"]:
            self.assert_rejected("secret", data(secret=bad))

    def test_one_to_eight_gates_each_a_uuid_and_no_repeats(self):
        self.assert_rejected("at least one gate", data(gateIds=[], actuators=[]))
        many = [f"6f1c0000-0000-4000-8000-00000000000{i}" for i in range(9)]
        actuators = [{"gateId": gate, "ipAddress": f"192.168.10.{20 + i}", "localKey": SECRET}
                     for i, gate in enumerate(many)]
        self.assert_rejected("at most 8 gates", data(gateIds=many, actuators=actuators))
        self.assert_rejected("gate id", data(**{"gateIds.0": "g1"}))
        self.assert_rejected("gate id", data(**{"gateIds.0": GATES[0] + "\n"}))
        self.assert_rejected("repeated", data(gateIds=[GATES[0], GATES[0].upper()]))
        self.assertEqual(len(provision.csv_rows(data(gateIds=many[:8], actuators=actuators[:8]))), 10 + 8 * 3)

    def test_every_gate_has_exactly_one_actuator_and_every_actuator_one_of_its_gates(self):
        self.assert_rejected(f"gate {GATES[1]} has no actuator", data(actuators=DATA["actuators"][:1]))
        self.assert_rejected(f"gate {GATES[0]} has more than one actuator", data(**{"actuators.1.gateId": GATES[0]}))
        other = "6f1c0000-0000-4000-8000-000000000009"
        self.assert_rejected(f"gate {other}, which isn't in gateIds", data(**{"actuators.1.gateId": other}))
        self.assert_rejected("gate id", data(**{"actuators.1.gateId": "g2"}))

    def test_each_local_key_must_decode_to_32_bytes(self):
        for bad in ["", SECRET[:-1], SECRET + "AA", SECRET.replace("A", "+", 1)]:
            self.assert_rejected(f"local key of gate {GATES[1]}", data(**{"actuators.1.localKey": bad}))

    def test_the_ssid_is_1_to_32_bytes(self):
        self.assert_rejected("SSID", data(**{"network.ssid": ""}))
        self.assert_rejected("SSID", data(**{"network.ssid": "x" * 33}))
        self.assert_rejected("SSID", data(**{"network.ssid": "ñ" * 17}))  # 34 bytes in UTF-8
        self.assert_rejected("SSID", data(**{"network.ssid": "two\nlines"}))
        self.assertEqual(provision.csv_rows(data(**{"network.ssid": "x" * 32}))[4][3], "x" * 32)

    def test_the_wifi_password_is_8_to_63_printable_ascii_characters(self):
        for bad in ["short12", "x" * 64, "contraseña-wifi", "tab\there12", "password\n"]:
            self.assert_rejected("Wi-Fi password", data(**{"network.password": bad}))
        for good in ["12345678", "x" * 63, ' a, "quoted" one ']:
            self.assertEqual(provision.csv_rows(data(**{"network.password": good}))[5][3], good)

    def test_addresses_must_be_ipv4(self):
        for field in ["ipAddress", "network.gateway", "actuators.0.ipAddress"]:
            for bad in ["", "192.168.10", "192.168.10.256", "192.168.010.20", "fe80::1", " 192.168.10.30"]:
                self.assert_rejected("IPv4", data(**{field: bad}))

    def test_the_netmask_is_contiguous_and_at_least_a_slash_8(self):
        for bad in ["255.0.255.0", "0.0.0.255", "255.255.255.1", "254.0.0.0", "0.0.0.0", "nope"]:
            self.assert_rejected("netmask", data(**{"network.netmask": bad}))
        wide = data(**{"network.netmask": "255.0.0.0", "ipAddress": "192.1.2.3"})
        self.assertEqual(provision.csv_rows(wide)[7][3], "255.0.0.0")

    def test_the_gateway_is_a_host_of_the_network(self):
        self.assert_rejected("gateway", data(**{"network.gateway": "192.168.10.0"}))
        self.assert_rejected("gateway", data(**{"network.gateway": "192.168.10.255"}))

    def test_every_ip_is_a_host_of_the_network_and_not_the_gateway(self):
        for field, what in [("ipAddress", "controller's IP"), ("actuators.1.ipAddress", f"IP of gate {GATES[1]}")]:
            for bad in ["192.168.11.20", "192.168.10.0", "192.168.10.255", "192.168.10.1"]:
                self.assert_rejected(what, data(**{field: bad}))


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

    def test_reads_the_data_from_stdin_and_writes_the_image_at_the_size_of_the_nvs_partition(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, _ = run("--output", str(output), stdin=json.dumps(DATA, indent=2))

            self.assertEqual(code, 0)
            self.assertEqual(output.stat().st_size, 0x6000)
            self.assertEqual(sorted(os.listdir(folder)), ["nvs.bin"], "no CSV with the secret left behind")

    def test_reads_the_data_from_a_file_with_data(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, _ = run("--data", str(FIXTURES / "nvs_fixture.json"), "--output", str(output),
                          stdin=FakeStdin(tty=True))

            self.assertEqual(code, 0)
            self.assertEqual(output.read_bytes(), (FIXTURES / "nvs_fixture.bin").read_bytes())

    def test_bad_data_exits_with_2_one_line_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, stderr = run("--output", str(output), stdin=json.dumps(data(controllerId="nope")))

            self.assertEqual(code, 2)
            self.assertEqual(stderr.count("\n"), 1, stderr)
            self.assertIn("controller id", stderr)
            self.assertFalse(output.exists())

    def test_what_isnt_json_exits_with_2_and_writes_nothing(self):
        for text in ["", "python tools/provision.py --secret=x", '{"controllerId": ']:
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

    def test_the_old_flags_are_gone(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, stderr = run("--controller-id", CONTROLLER_ID, f"--secret={SECRET}", "--gate", GATES[0],
                               "--output", str(output), stdin=json.dumps(DATA))

            self.assertEqual(code, 2)
            self.assertIn("unrecognized arguments", stderr)
            self.assertFalse(output.exists())

    def test_the_host_tests_fixture_is_this_script_output(self):
        """The firmware's tests load this image: regenerating it from its JSON gives the same bytes."""
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            subprocess.run(
                [sys.executable, str(Path(provision.__file__)), "--output", str(output)],
                input=(FIXTURES / "nvs_fixture.json").read_bytes(),
                check=True,
            )
            self.assertEqual(output.read_bytes(), (FIXTURES / "nvs_fixture.bin").read_bytes())


if __name__ == "__main__":
    unittest.main()
