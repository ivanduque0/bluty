"""Tests for provision.py. Run with ESP-IDF's Python: `python -m unittest` in this folder."""

import base64
import io
import os
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr
from pathlib import Path

import provision

CONTROLLER_ID = "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab"
# Bytes 0..31 as the CMS sends a secret: base64url, unpadded (43 characters).
SECRET = "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8"
GATES = ["6f1c0000-0000-4000-8000-000000000001", "6f1c0000-0000-4000-8000-000000000002"]
FIXTURE = Path(__file__).parent.parent / "test" / "host" / "main" / "fixtures" / "nvs_fixture.bin"


def run(*args):
    """Runs the command line; returns (exit code, stderr)."""
    stderr = io.StringIO()
    with redirect_stderr(stderr):
        try:
            code = provision.main(list(args))
        except SystemExit as exit:
            code = exit.code
    return code, stderr.getvalue()


class CsvTest(unittest.TestCase):
    def test_the_rows_nvs_partition_gen_reads(self):
        self.assertEqual(
            provision.csv_rows(CONTROLLER_ID, SECRET, GATES),
            [
                ["key", "type", "encoding", "value"],
                ["bluty", "namespace", "", ""],
                ["controller_id", "data", "string", CONTROLLER_ID],
                ["secret", "data", "hex2bin", bytes(range(32)).hex()],
                ["gate_count", "data", "u8", "2"],
                ["gate0", "data", "string", GATES[0]],
                ["gate1", "data", "string", GATES[1]],
            ],
        )

    def test_ids_are_written_in_lower_case_as_the_app_sends_them(self):
        rows = provision.csv_rows(CONTROLLER_ID.upper(), SECRET, [GATES[0].upper()])
        self.assertEqual(rows[2][3], CONTROLLER_ID)
        self.assertEqual(rows[5][3], GATES[0])

    def test_a_padded_secret_is_the_same_key(self):
        self.assertEqual(provision.csv_rows(CONTROLLER_ID, SECRET + "=", GATES)[3][3], bytes(range(32)).hex())


class ValidationTest(unittest.TestCase):
    def assert_rejected(self, message, controller_id=CONTROLLER_ID, secret=SECRET, gates=GATES):
        with self.assertRaises(ValueError) as raised:
            provision.csv_rows(controller_id, secret, gates)
        self.assertIn(message, str(raised.exception))

    def test_the_controller_id_must_be_a_uuid(self):
        for bad in ["", "3f2a9c1d", CONTROLLER_ID + "0", CONTROLLER_ID.replace("-", ""), "{" + CONTROLLER_ID + "}",
                    CONTROLLER_ID + "\n"]:
            self.assert_rejected("controller id", controller_id=bad)
        self.assert_rejected("gate id", gates=[GATES[0] + "\n"])

    def test_the_secret_must_decode_to_32_bytes(self):
        for bad in ["", SECRET[:-1], SECRET + "AA", SECRET.replace("A", "+", 1), SECRET.replace("A", "*", 1)]:
            self.assert_rejected("secret", secret=bad)

    def test_one_to_eight_gates_each_a_uuid_and_no_repeats(self):
        self.assert_rejected("at least one gate", gates=[])
        many = [f"6f1c0000-0000-4000-8000-00000000000{i}" for i in range(9)]
        self.assert_rejected("at most 8 gates", gates=many)
        self.assert_rejected("gate id", gates=["g1"])
        self.assert_rejected("repeated", gates=[GATES[0], GATES[0].upper()])
        self.assertEqual(len(provision.csv_rows(CONTROLLER_ID, SECRET, many[:8])), 5 + 8)


class CommandLineTest(unittest.TestCase):
    def test_writes_the_image_at_the_size_of_the_nvs_partition(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            gates = [arg for gate in GATES for arg in ("--gate", gate)]
            code, _ = run("--controller-id", CONTROLLER_ID, "--secret", SECRET, *gates, "--output", str(output))

            self.assertEqual(code, 0)
            self.assertEqual(output.stat().st_size, 0x6000)
            self.assertEqual(sorted(os.listdir(folder)), ["nvs.bin"], "no CSV with the secret left behind")

    def test_a_secret_starting_with_a_dash_works_as_secret_equals(self):
        """1 secret in 64 starts with "-": the CMS's command passes it as --secret=…"""
        dashed = base64.urlsafe_b64encode(bytes([0xF8]) + bytes(31)).decode().rstrip("=")
        self.assertTrue(dashed.startswith("-"))
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, _ = run("--controller-id", CONTROLLER_ID, f"--secret={dashed}", "--gate", GATES[0],
                          "--output", str(output))

            self.assertEqual(code, 0)
            self.assertTrue(output.exists())

    def test_bad_input_exits_with_2_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            code, stderr = run("--controller-id", "nope", "--secret", SECRET, "--gate", GATES[0], "--output", str(output))

            self.assertEqual(code, 2)
            self.assertIn("controller id", stderr)
            self.assertFalse(output.exists())

    def test_the_host_tests_fixture_is_this_script_output(self):
        """The firmware's tests load this image: regenerating it gives the same bytes."""
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "nvs.bin"
            gates = [arg for gate in GATES for arg in ("--gate", gate)]
            subprocess.run(
                [sys.executable, str(Path(provision.__file__)), "--controller-id", CONTROLLER_ID, "--secret", SECRET,
                 *gates, "--output", str(output)],
                check=True,
            )
            self.assertEqual(output.read_bytes(), FIXTURE.read_bytes())


if __name__ == "__main__":
    unittest.main()
