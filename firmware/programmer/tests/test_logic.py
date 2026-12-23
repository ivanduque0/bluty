import contextlib
import datetime
import io
import os
import json
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest import mock

import requests
import serial
from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec

from bluty_programmer import boards, certificates, devices, executable, flasher, make_dist, monitor, provisioning, settings
from bluty_programmer.api import Api, ApiError

CONTROLLER_ID = "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab"
ACTUATOR_ID = "7d1e3f5a-9b2c-4d6e-8f0a-1b3c5d7e9f2a"
GATE_ID = "6f1c0000-0000-4000-8000-000000000001"
KEY = "A" * 43
NETWORK = {"ssid": "bluty-building", "password": "correct-horse-battery", "netmask": "255.255.255.0",
           "gateway": "192.168.1.1"}


def controller_data(connectivity="ble_only"):
    return {"controllerId": CONTROLLER_ID, "secret": KEY, "connectivity": connectivity, "gateIds": [GATE_ID],
            "ipAddress": "192.168.1.10", "network": NETWORK,
            "actuators": [{"actuatorId": ACTUATOR_ID, "gateId": GATE_ID, "ipAddress": "192.168.1.20", "localKey": KEY}]}


ACTUATOR_DATA = {"actuatorId": ACTUATOR_ID, "ipAddress": "192.168.1.20", "network": NETWORK,
                 "controllers": [{"controllerId": CONTROLLER_ID, "ipAddress": "192.168.1.10", "localKey": KEY}]}


def make_ca(folder):
    """As certs.sh makes it, without needing openssl."""
    key, now = ec.generate_private_key(ec.SECP256R1()), datetime.datetime.now(datetime.timezone.utc)
    name = x509.Name.from_rfc4514_string("CN=bluty local CA,O=bluty")
    cert = (x509.CertificateBuilder().subject_name(name).issuer_name(name).public_key(key.public_key())
            .serial_number(x509.random_serial_number()).not_valid_before(now)
            .not_valid_after(now + datetime.timedelta(days=30))
            .add_extension(x509.BasicConstraints(True, None), critical=True).sign(key, hashes.SHA256()))
    (folder / "ca.crt").write_bytes(cert.public_bytes(serialization.Encoding.PEM))
    (folder / "ca.key").write_bytes(key.private_bytes(
        serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()))


class Response:
    def __init__(self, status, data=None):
        self.status_code = status
        self.content = b"" if data is None else json.dumps(data).encode()

    def json(self):
        return json.loads(self.content)


class Http:
    def __init__(self, *responses):
        self.responses, self.calls = list(responses), []

    def request(self, method, url, **options):
        self.calls.append((method, url, options))
        response = self.responses.pop(0)
        if isinstance(response, Exception):
            raise response
        return response


TOKENS = {"accessToken": "a1", "refreshToken": "r1", "expiresIn": 900}
RENEWED = {"accessToken": "a2", "refreshToken": "r2", "expiresIn": 900}


class ApiTest(unittest.TestCase):
    def signed_in(self, *responses):
        http = Http(Response(200, TOKENS), Response(200, {"role": "technician"}), *responses)
        api = Api("http://server:3000/", http)
        api.login("a@b.co", "secret")
        del http.calls[1]  # the role's
        return api, http

    def test_sends_the_token_and_never_follows_a_redirect(self):
        api, http = self.signed_in(Response(200, []))
        self.assertEqual(api.contracts(), [])
        method, url, options = http.calls[1]
        self.assertEqual((method, url), ("GET", "http://server:3000/cms/contracts"))
        self.assertEqual(options["headers"], {"Authorization": "Bearer a1"})
        self.assertFalse(options["allow_redirects"])

    def test_renews_an_expired_token_once_and_repeats_the_call(self):
        api, http = self.signed_in(Response(401, {}), Response(200, RENEWED), Response(200, ["ok"]))
        self.assertEqual(api.contracts(), ["ok"])
        self.assertEqual(http.calls[2][2]["json"], {"refreshToken": "r1"})
        self.assertEqual(http.calls[3][2]["headers"], {"Authorization": "Bearer a2"})

    def test_a_wrong_password_is_told_apart_and_renews_nothing(self):
        api, http = self.signed_in(Response(400, {"code": "WRONG_CURRENT_PASSWORD", "message": "x"}))
        device = devices.Device("actuator", "d1", "c1", "Gate", "192.168.1.20", "net", 1)
        with self.assertRaises(ApiError) as caught:
            api.provisioning(device, "bad")
        self.assertEqual(caught.exception.code, "WRONG_CURRENT_PASSWORD")
        self.assertTrue(http.calls[1][1].endswith("/cms/contracts/c1/actuators/d1/provisioning"))
        self.assertEqual(len(http.calls), 2)

    def test_explains_no_connection_and_an_account_without_permission(self):
        for response, text in ((requests.ConnectionError(), "Can't reach"), (Response(403, {}), "super admin")):
            api, _ = self.signed_in(response)
            with self.assertRaisesRegex(ApiError, text):
                api.contracts()

    def test_only_a_super_admin_or_a_technician_signs_in(self):
        for role in ("super_admin", "technician"):
            http = Http(Response(200, TOKENS), Response(200, {"role": role}))
            Api("http://server:3000", http).login("a@b.co", "secret")
            self.assertEqual(http.calls[1][:2], ("GET", "http://server:3000/cms/auth/me"))
        for answer, text in ((Response(200, {"role": "staff"}), "super admin or a technician"),
                             (Response(503, {}), "503")):
            http = Http(Response(200, TOKENS), answer, Response(204))
            api = Api("http://server:3000", http)
            with self.assertRaisesRegex(ApiError, text):
                api.login("a@b.co", "secret")
            self.assertTrue(http.calls[2][1].endswith("/cms/auth/logout"))
            self.assertIsNone(api._access)

    def test_logout_forgets_the_session_even_when_the_server_is_down(self):
        api, http = self.signed_in(requests.ConnectionError())
        api.logout()
        self.assertEqual(http.calls[1][2]["json"], {"refreshToken": "r1"})
        self.assertIsNone(api._access)


class DevicesTest(unittest.TestCase):
    def test_names_actuators_by_gate_and_says_what_is_missing(self):
        api = mock.Mock()
        api.networks.return_value = [{"id": "n1", "ssid": "building"}]
        api.gates.return_value = [{"id": "g1", "name": "Main gate"}, {"id": "g2", "name": "Garage", "type": "pedestrian"}]
        base = {"ipAddress": "192.168.1.10", "connectivity": "online"}
        api.controllers.return_value = [{**base, "id": "c1", "name": "Lobby", "networkId": "n1"},
                                        {**base, "id": "c2", "name": "Roof", "networkId": None}]
        api.linked_actuators.side_effect = lambda _, controller: [{"actuatorId": "a1"}] if controller == "c1" else []
        api.actuators.return_value = [{"id": "a1", "gateId": "g1", "ipAddress": "192.168.1.20", "networkId": "n1"},
                                      {"id": "a2", "gateId": "g2", "ipAddress": "192.168.1.21", "networkId": "n1"}]
        controllers, actuators = devices.load(api, "contract")
        self.assertEqual([(d.name, d.problem) for d in controllers], [("Lobby", None), ("Roof", "network")])
        self.assertEqual([(d.name, d.problem) for d in actuators], [("Main gate", None), ("Garage", "links")])
        # A backend from before gates had a type says nothing: a vehicle one.
        self.assertEqual([d.gate_type for d in actuators], ["vehicle", "pedestrian"])


class SettingsTest(unittest.TestCase):
    def test_never_writes_a_password(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "settings.json"
            settings.save({"server": "http://x", "email": "a@b.co", "password": "secret"}, path)
            self.assertNotIn("secret", path.read_text())
            self.assertEqual(settings.load(path)["email"], "a@b.co")

    def test_the_server_comes_from_the_env_file_and_the_terminal_wins(self):
        with tempfile.TemporaryDirectory() as folder:
            path, env_file = Path(folder) / "settings.json", Path(folder) / "local-env"
            path.write_text('{"server": "http://old"}')
            for content, terminal, server in ((None, "", "http://localhost:3000"),
                                              ("BLUTY_API_URL=\n", "", "http://localhost:3000"),
                                              ('# note\nBLUTY_API_URL="http://file:3000/"\n', "", "http://file:3000"),
                                              (None, "https://terminal", "https://terminal")):
                if content is not None:
                    env_file.write_text(content)
                with mock.patch.dict(settings.os.environ, {"BLUTY_API_URL": terminal}):
                    self.assertEqual(settings.load(path, env_file)["server"], server)
            settings.save({"server": "http://x", "email": "a@b.co"}, path)
            self.assertNotIn("server", path.read_text())

    def test_a_broken_file_gives_the_defaults(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "settings.json"
            path.write_text("[1")
            values = settings.load(path)
            self.assertEqual(values["email"], "")
            self.assertEqual(values["broker"], "")

    def test_the_brokers_address_is_this_computers_on_the_boards_network(self):
        probe = mock.MagicMock()
        probe.__enter__.return_value = probe
        probe.getsockname.return_value = ("192.168.1.50", 40000)
        with mock.patch.object(settings.socket, "socket", return_value=probe):
            self.assertEqual(settings.local_broker("192.168.1.10"), "mqtts://192.168.1.50:8883")
            probe.connect.assert_called_once_with(("192.168.1.10", 9))
            probe.connect.side_effect = OSError
            self.assertEqual(settings.local_broker("192.168.1.10"), "mqtts://localhost:8883")

    def test_only_a_broker_someone_wrote_is_remembered(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "settings.json"
            path.write_text('{"broker": "mqtts://10.2.0.2:8883"}')
            self.assertEqual(settings.load(path)["broker"], "")
            settings.save({"broker": "", "email": "a@b.co"}, path)
            self.assertEqual(settings.load(path)["broker"], "")
            settings.save({"broker": "mqtts://broker.example.com:8883"}, path)
            self.assertEqual(settings.load(path)["broker"], "mqtts://broker.example.com:8883")


class ExecutableTest(unittest.TestCase):
    """The .exe, which has no Python to call: it runs the tools by calling itself."""

    def test_paths_inside_the_executable_and_next_to_it(self):
        inside, beside = settings.places(Path("/tmp/_MEI1"), Path("/apps/bluty-programmer.exe"))
        self.assertEqual(inside["ROOT"], Path("/tmp/_MEI1"))
        self.assertEqual(beside["ENV_FILE"], Path("/apps/.env"))
        self.assertEqual(beside["CERTS_DIR"], Path("/apps/certs"))

    def test_runs_the_tools_as_python_m_would(self):
        output = io.TextIOWrapper(io.BytesIO(), encoding="cp1252")
        with contextlib.redirect_stdout(output):
            self.assertEqual(executable.main(["-m", "esptool", "version"]), 0)
        output.flush()
        self.assertIn(b"esptool", output.buffer.getvalue())

    def test_runs_nothing_else(self):
        with self.assertRaises(SystemExit) as ended:
            executable.main(["-m", "http.server"])
        self.assertTrue(ended.exception.code)

    def test_only_a_chosen_certificates_folder_is_remembered(self):
        """The usual one is next to the .exe, which can be moved."""
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "settings.json"
            values = settings.load(path)
            settings.save(values, path)
            with mock.patch.object(settings, "CERTS_DIR", Path("/moved/certs")):
                self.assertEqual(settings.load(path)["certs"], str(Path("/moved/certs")))
            settings.save(values | {"certs": "/chosen"}, path)
            self.assertEqual(settings.load(path)["certs"], "/chosen")

    def test_a_certificate_that_can_not_be_written_leaves_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            folder = Path(folder)
            make_ca(folder)

            def full(path, content):
                with open(path, "wb") as file:
                    file.write(content[:10])
                raise OSError("disk full")

            with mock.patch.object(Path, "write_bytes", full), self.assertRaises(provisioning.ProvisioningError):
                provisioning.ensure_certificate(str(folder), "c-1")
            self.assertEqual(sorted(path.name for path in folder.iterdir()), ["ca.crt", "ca.key"])

    def test_a_certificate_name_that_could_leave_the_folder_is_refused(self):
        for name in ("../x", "a/b", "-x", "", "ca", "Broker"):
            with self.subTest(name), tempfile.TemporaryDirectory() as folder:
                make_ca(Path(folder))
                before = sorted(path.name for path in Path(folder).iterdir())
                with self.assertRaises(ValueError):
                    certificates.create(Path(folder) / "ca.crt", Path(folder) / "ca.key", Path(folder) / "new.crt",
                                        Path(folder) / "new.key", name)
                self.assertEqual(sorted(path.name for path in Path(folder).iterdir()), before)

    def test_the_firmware_inside_is_never_outdated(self):
        """partitions.csv travels in it without the rest of the source."""
        with mock.patch.object(boards, "FROZEN", True):
            self.assertIsNone(boards.source_hash("controller"))


class BoardsTest(unittest.TestCase):
    def project(self, folder, kind="controller"):
        """A firmware project with its source and a dist/ made from it."""
        project = Path(folder) / kind
        (project / "main").mkdir(parents=True)
        (project / "main" / "main.c").write_text("int a;\n")
        build = Path(folder) / "build"
        build.mkdir()
        app = b"\0" * 32 + boards.APP_DESCRIPTION + b"\0" * 12 + b"abc123".ljust(32, b"\0") + b"bluty".ljust(32, b"\0")
        (build / "app.bin").write_bytes(app + b"02:26:37".ljust(16, b"\0") + b"Nov  2 2026".ljust(16, b"\0"))
        make_dist.write(kind, ("dio", "40m", "2MB"), {0x10000: build / "app.bin"}, folder)
        return project

    def test_reads_the_firmware_ready_to_flash(self):
        with tempfile.TemporaryDirectory() as folder:
            project = self.project(folder)
            firmware = boards.firmware("controller", folder)
            self.assertEqual((firmware.version, firmware.built), ("abc123", "Nov  2 2026"))
            self.assertEqual((firmware.mode, firmware.freq, firmware.size), ("dio", "40m", "2MB"))
            self.assertEqual(firmware.images, ((0x10000, project / "dist" / "app.bin"),))
            self.assertFalse(firmware.outdated)

    def test_says_when_the_source_changed_after_the_firmware_was_made(self):
        with tempfile.TemporaryDirectory() as folder:
            source = self.project(folder) / "main" / "main.c"
            source.write_bytes(b"int a;\r\n")  # git on Windows
            self.assertFalse(boards.firmware("controller", folder).outdated)
            source.write_text("int b;\n")
            self.assertTrue(boards.firmware("controller", folder).outdated)
            source.unlink()  # only the binaries, without the source
            self.assertFalse(boards.firmware("controller", folder).outdated)

    def test_a_damaged_or_missing_firmware_is_refused(self):
        with tempfile.TemporaryDirectory() as folder:
            image = self.project(folder) / "dist" / "app.bin"
            image.write_bytes(image.read_bytes() + b"x")
            with self.assertRaisesRegex(boards.FirmwareMissing, "damaged"):
                boards.firmware("controller", folder)
            image.unlink()
            with self.assertRaisesRegex(boards.FirmwareMissing, "make_dist controller"):
                boards.firmware("controller", folder)
            with self.assertRaisesRegex(boards.FirmwareMissing, "make_dist actuator"):
                boards.firmware("actuator", folder)

    def test_a_new_firmware_replaces_the_whole_one_before(self):
        with tempfile.TemporaryDirectory() as folder:
            project = self.project(folder)
            (project / "dist" / "old.bin").write_bytes(b"x")
            make_dist.write("controller", ("dio", "40m", "2MB"), {0x10000: Path(folder) / "build" / "app.bin"}, folder)
            self.assertEqual({path.name for path in (project / "dist").iterdir()}, {"app.bin", "manifest.json"})

    def test_the_firmware_in_the_repository_is_current(self):
        for kind in ("controller", "actuator"):
            firmware = boards.firmware(kind)
            self.assertFalse(firmware.outdated, f"run make_dist {kind}")
            self.assertEqual(firmware.version, boards.source_hash(kind)[:12])
            for _, path in firmware.images:
                self.assertNotIn(b"/Users/", path.read_bytes())
                self.assertNotIn(b"/home/", path.read_bytes())

    def test_the_data_goes_where_the_controllers_partition_table_says(self):
        table = (settings.FIRMWARE / "controller" / "partitions.csv").read_text()
        nvs = next(line for line in table.splitlines() if line.startswith("nvs,"))
        self.assertEqual(int(nvs.split(",")[3], 16), boards.NVS_OFFSET)


class ProvisioningTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)

    def test_builds_both_boards_images_with_their_own_scripts(self):
        image = self.folder / "nvs.bin"
        for kind, data, options in (("controller", controller_data(), ()),
                                    ("actuator", ACTUATOR_DATA, provisioning.relay_options(1000, True))):
            provisioning.build_image(kind, data, image, options)
            content = image.read_bytes()
            self.assertEqual(len(content), 0x6000)
            self.assertIn(b"bluty-building", content)
            image.unlink()

    def test_the_relay_settings_reach_the_image(self):
        first, second = self.folder / "a.bin", self.folder / "b.bin"
        provisioning.build_image("actuator", ACTUATOR_DATA, first, provisioning.relay_options(1000, True))
        provisioning.build_image("actuator", ACTUATOR_DATA, second, provisioning.relay_options(1000, False))
        self.assertNotEqual(first.read_bytes(), second.read_bytes())

    def test_bad_data_gives_the_scripts_reason_and_no_image(self):
        image = self.folder / "nvs.bin"
        with self.assertRaisesRegex(provisioning.ProvisioningError, "relay pulse must be 100 to 10000"):
            provisioning.build_image("actuator", ACTUATOR_DATA, image, provisioning.relay_options(5, True))
        self.assertFalse(image.exists())

    def test_an_online_controller_needs_mqtt_as_the_data_says(self):
        self.assertTrue(provisioning.needs_mqtt("controller", controller_data("online")))
        self.assertFalse(provisioning.needs_mqtt("controller", controller_data()))
        self.assertFalse(provisioning.needs_mqtt("actuator", ACTUATOR_DATA))

    def test_a_certificate_is_created_only_where_the_cas_key_is(self):
        self.assertEqual(provisioning.certificate_status(self.folder, CONTROLLER_ID), "missing")
        (self.folder / "ca.crt").touch()
        self.assertEqual(provisioning.certificate_status(self.folder, CONTROLLER_ID), "missing")
        (self.folder / "ca.key").touch()
        self.assertEqual(provisioning.certificate_status(self.folder, CONTROLLER_ID), "create")
        (self.folder / f"{CONTROLLER_ID}.crt").touch()
        self.assertEqual(provisioning.certificate_status(self.folder, CONTROLLER_ID), "missing")
        (self.folder / f"{CONTROLLER_ID}.key").touch()
        self.assertEqual(provisioning.certificate_status(self.folder, CONTROLLER_ID), "ready")

    def test_the_certificate_created_goes_into_the_image_and_is_kept(self):
        make_ca(self.folder)
        provisioning.ensure_certificate(self.folder, CONTROLLER_ID)
        _, cert, key = provisioning.certificate_files(self.folder, CONTROLLER_ID)
        made = cert.read_bytes(), key.read_bytes()
        if os.name == "posix":  # Windows has no such permissions
            self.assertEqual(key.stat().st_mode & 0o777, 0o600)
        provisioning.ensure_certificate(self.folder, CONTROLLER_ID)
        self.assertEqual((cert.read_bytes(), key.read_bytes()), made)
        image = self.folder / "nvs.bin"
        provisioning.build_image("controller", controller_data("online"), image,
                                 provisioning.mqtt_options("mqtts://192.168.1.50:8883", self.folder, CONTROLLER_ID))
        self.assertIn(b"mqtts://192.168.1.50:8883", image.read_bytes())

    def test_the_certificate_is_like_the_ones_of_certs_sh(self):
        make_ca(self.folder)
        provisioning.ensure_certificate(self.folder, CONTROLLER_ID)
        cert = x509.load_pem_x509_certificate((self.folder / f"{CONTROLLER_ID}.crt").read_bytes())
        self.assertEqual(cert.subject.rfc4514_string(), f"CN={CONTROLLER_ID},O=bluty")
        self.assertEqual((cert.not_valid_after_utc - cert.not_valid_before_utc).days, 825)
        self.assertEqual(cert.public_key().curve.name, "secp256r1")
        extensions = {extension.oid._name: extension.value for extension in cert.extensions}
        self.assertFalse(extensions["basicConstraints"].ca)
        self.assertTrue(extensions["keyUsage"].digital_signature)
        self.assertEqual([usage._name for usage in extensions["extendedKeyUsage"]], ["clientAuth"])

    def test_a_ca_whose_key_is_another_ones_creates_nothing(self):
        make_ca(self.folder)
        other = self.folder / "other"
        other.mkdir()
        make_ca(other)
        (self.folder / "ca.key").write_bytes((other / "ca.key").read_bytes())
        for broken in (None, b"not a key"):
            if broken:
                (self.folder / "ca.key").write_bytes(broken)
            with self.assertRaisesRegex(provisioning.ProvisioningError, "Couldn't create the certificate"):
                provisioning.ensure_certificate(self.folder, CONTROLLER_ID)
            self.assertEqual({path.name for path in self.folder.iterdir()}, {"ca.crt", "ca.key", "other"})


class FlasherTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.nvs = Path(folder.name) / "nvs.bin"
        self.app = Path(folder.name) / "app.bin"
        self.nvs.write_bytes(b"\0" * 100)
        self.app.write_bytes(b"\0" * 300)
        self.firmware = boards.Firmware("1", "", "dio", "40m", "2MB", ((0x10000, self.app),))

    def test_everything_erases_first_and_writes_the_data_too(self):
        run = mock.Mock()
        flasher.flash("/dev/x", "controller", self.nvs, self.firmware, print, run=run)
        args = run.call_args.args[0]
        self.assertEqual(args[:7], ["--chip", "esp32", "--port", "/dev/x", "--baud", "460800", "write-flash"])
        self.assertIn("--erase-all", args)
        self.assertEqual(args[-4:], ["0x9000", str(self.nvs), "0x10000", str(self.app)])

    def test_only_the_data_leaves_the_firmware_alone(self):
        run = mock.Mock()
        flasher.flash("/dev/x", "actuator", self.nvs, None, print, run=run)
        self.assertEqual(run.call_args.args[0], ["--chip", "esp8266", "--port", "/dev/x", "--baud", "115200",
                                                 "write-flash", "0x9000", str(self.nvs)])

    def test_progress_weighs_each_file_by_its_size(self):
        progress = []

        def run(_, on_line):
            for line in ("Writing at 0x00009000 [===>  ]  50.0% 50/100 bytes...", "Writing at 0x00010000 [=>  ]  50.0% 1/2"):
                on_line(line)

        flasher.flash("/dev/x", "controller", self.nvs, self.firmware, lambda _: None, progress.append, run)
        self.assertEqual(progress, [0.125, 0.625, 1.0])

    def test_reads_the_chip_and_doesnt_leave_the_esp01s_bootloader(self):
        run = mock.Mock(return_value="Connected to ESP8266 on /dev/x:\nChip type:          ESP8266EX")
        self.assertEqual(flasher.detect("/dev/x", "actuator", run=run).chip, "ESP8266")
        self.assertIn("no-reset", run.call_args.args[0])
        run.return_value = "Connected to ESP32-S3 on /dev/x:\nDetected flash size: 4MB"
        self.assertEqual(flasher.detect("/dev/x", "controller", run=run), flasher.Detected("ESP32-S3", "4MB"))

    def test_a_failure_says_whether_the_board_was_touched(self):
        for text, touched in (("Failed to connect to ESP32", False), ("Erasing flash memory...\\nerror: lost", True)):
            with self.assertRaises(flasher.FlashError) as caught:
                flasher.esptool([], lambda _: None, [sys.executable, "-c", f"print('{text}'); raise SystemExit(2)"])
            self.assertEqual(caught.exception.touched, touched)

    def test_the_installed_esptool_takes_our_arguments(self):
        """Up to opening the port: no board needed, and it catches a renamed option."""
        for firmware in (self.firmware, None):
            with self.assertRaisesRegex(flasher.FlashError, "Couldn't open the port"):
                flasher.flash("/dev/bluty-no-such-port", "controller", self.nvs, firmware, lambda _: None)


class Link:
    """A serial port that gives `chunks`, then stays silent or fails."""

    def __init__(self, chunks, fail=False):
        self.chunks, self.fail, self.lines, self.in_waiting = list(chunks), fail, [], 0
        self.dtr = self.rts = None

    def __setattr__(self, name, value):
        if name in ("dtr", "rts") and value is not None:
            self.lines.append((name, value))
        super().__setattr__(name, value)

    def open(self):
        self.opened = (self.port, self.baudrate, self.dtr, self.rts)

    def read(self, _):
        if self.chunks:
            return self.chunks.pop(0)
        if self.fail:
            raise serial.SerialException("unplugged")
        time.sleep(0.01)
        return b""

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.closed = True


class MonitorTest(unittest.TestCase):
    def run_monitor(self, *links, until, **options):
        lines, states, pending = [], [], list(links)
        watched = monitor.Monitor(lines.append, states.append, lambda: pending.pop(0) if pending else links[-1])
        watched.start("/dev/x", 74880, **options)
        deadline = time.monotonic() + 5
        while not until(lines, states) and time.monotonic() < deadline:
            time.sleep(0.01)
        watched.stop()
        return lines, states

    def test_joins_split_lines_and_removes_colours(self):
        link = Link([b"\x1b[0;32mI (4) bluty: Joi", b"ned building\x1b[0m\r\nE (5) x: bad\n"])
        lines, states = self.run_monitor(link, until=lambda lines, _: len(lines) == 2)
        self.assertEqual(lines, ["I (4) bluty: Joined building", "E (5) x: bad"])
        self.assertEqual(states, ["connected", "closed"])
        self.assertEqual(link.opened, ("/dev/x", 74880, False, False))
        self.assertTrue(link.closed)

    def test_a_board_plugged_again_is_picked_up(self):
        with mock.patch.object(monitor, "RETRY_SECONDS", 0.01):
            lines, states = self.run_monitor(Link([b"one\n"], fail=True), Link([b"two\n"]),
                                             until=lambda lines, _: len(lines) == 2)
        self.assertEqual(lines, ["one", "two"])
        self.assertEqual(states, ["connected", "waiting", "connected", "closed"])

    def test_reset_boots_normally(self):
        link = Link([])
        self.run_monitor(link, until=lambda *_: len(link.lines) >= 5, reset=True)
        self.assertEqual(link.lines[-3:], [("dtr", False), ("rts", True), ("rts", False)])

    def test_levels(self):
        self.assertEqual([monitor.level(line) for line in ("E (1) a: b", "W (1) a: b", "I (1) a: b", "Error")],
                         ["error", "warning", "info", "info"])


class BootChecksTest(unittest.TestCase):
    def test_follows_an_online_controller(self):
        checks = monitor.BootChecks("controller", online=True)
        self.assertTrue(checks.feed("I (6) bluty: Advertising as BLUTY-3F2A"))
        self.assertTrue(checks.started)
        self.assertFalse(checks.complete)
        for line in ("I (7) link: Joined building", "I (8) mqtt: Time set by SNTP",
                     "I (9) mqtt: Connected to mqtts://192.168.1.50:8883: online (heap free 9 bytes, lowest 8)"):
            self.assertTrue(checks.feed(line))
        self.assertTrue(checks.complete)
        self.assertEqual(checks.details["bluetooth"], "BLUTY-3F2A")

    def test_an_actuator_and_rejected_data(self):
        checks = monitor.BootChecks("actuator")
        checks.feed(f"I (1) bluty: Actuator {ACTUATOR_ID}: 1 controller(s), 1000 ms pulse")
        self.assertTrue(checks.started)
        checks.feed("E (1) bluty: Unprovisioned: ip is missing; relay untouched")
        self.assertEqual(checks.problem, "ip is missing; relay untouched")

    def test_the_checks_match_what_the_firmwares_log(self):
        """The patterns are only worth something while the firmware still says it that way."""
        controller = "".join(path.read_text() for path in (settings.FIRMWARE / "controller" / "main").glob("*.c"))
        actuator = "".join(path.read_text() for path in (settings.FIRMWARE / "actuator" / "main").glob("*.c"))
        for text in ("Advertising as %s", "Joined %s", "Time set by SNTP", "Connected to %s: online", "Unprovisioned: %s"):
            self.assertIn(text, controller)
        for text in ("Actuator %s: %u controller(s)", "Joined %s", "Unprovisioned: %s"):
            self.assertIn(text, actuator)


if __name__ == "__main__":
    unittest.main()
