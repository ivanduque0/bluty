"""Drives the real window, with a fake API and no board. Skipped where there's no display."""

import dataclasses
import time
import tkinter
import unittest
from unittest import mock

try:
    import customtkinter as ctk

    from bluty_programmer import app, boards, flasher, i18n, settings
except ImportError as error:
    raise unittest.SkipTest(str(error)) from error

from bluty_programmer.api import ApiError
from bluty_programmer.devices import Device

FIRMWARE = boards.Firmware("abc", "Nov  2 2026", "dio", "40m", "2MB", ())


class AppTest(unittest.TestCase):
    def setUp(self):
        self.addCleanup(i18n.use, i18n.DEFAULT)
        for target, name, value in ((settings, "save", mock.Mock()), (app, "ports", lambda: ["/dev/board"]),
                                    (app.boards, "firmware", lambda kind: FIRMWARE),
                                    (app.provisioning, "build_image", mock.Mock())):
            patch = mock.patch.object(target, name, value)
            patch.start()
            self.addCleanup(patch.stop)
        try:
            self.window = app.App(mock.Mock, {"server": "http://x", "email": "a@b.co", "broker": "mqtts://x:8883",
                                              "certs": "/nowhere"})
        except tkinter.TclError as error:
            self.skipTest(str(error))
        self.window.monitor = mock.Mock(running=False)
        self.addCleanup(self.window.destroy)
        self.window.api = mock.Mock()
        self.window.api.provisioning.return_value = {"connectivity": "ble_only"}
        self.window.contract = {"id": "c", "name": "Building"}
        self.window.device = Device("controller", "d", "c", "Lobby", "192.168.1.10", "net", 1)
        self.window.port = "/dev/board"

    def wait(self, ready):
        deadline = time.monotonic() + 5
        while not ready() and time.monotonic() < deadline:
            self.window.update()
            time.sleep(0.01)
        self.assertTrue(ready())

    def find(self, text, parent=None):
        for child in (parent or self.window).winfo_children():
            if isinstance(child, (ctk.CTkButton, ctk.CTkLabel, ctk.CTkRadioButton)) and child.cget("text") == text:
                return child
            found = self.find(text, child)
            if found:
                return found
        return None

    def test_nothing_can_take_the_port_while_loading(self):
        release = []

        def flash(*_):
            while not release:
                time.sleep(0.01)

        with mock.patch.object(app.flasher, "flash", flash):
            self.window._load("secret", FIRMWARE)
            self.window.monitor.stop.assert_called_once()
            self.window.update()
            self.assertIsNone(self.find("Monitor"))
            self.assertIsNone(self.find("ES"))
            self.find("Sign out").invoke()
            self.assertIsNotNone(self.find("Loading the board"))
            release.append(True)
            self.wait(lambda: self.find("Lobby: load complete"))
        self.assertFalse(self.window.flashing)
        self.window.monitor.start.assert_called_once_with("/dev/board", 115200, reset=True)

    def test_a_wrong_password_goes_back_and_flashes_nothing(self):
        self.window.api.provisioning.side_effect = ApiError("The password isn't right.", "WRONG_CURRENT_PASSWORD")
        with mock.patch.object(app.flasher, "flash") as flash:
            self.window._load("bad", FIRMWARE)
            self.wait(lambda: self.find("The password isn't right."))
        flash.assert_not_called()
        self.assertIsNotNone(self.find("Load board"))

    def test_a_failure_after_erasing_says_the_board_needs_loading_again(self):
        with mock.patch.object(app.flasher, "flash", side_effect=flasher.FlashError("The board didn't answer.", True)):
            self.window._load("secret", FIRMWARE)
            self.wait(lambda: self.find("The board didn't answer."))
        self.assertIsNotNone(self.find("It was left half written: load it again."))

    def test_the_sign_in_shows_the_server_only_when_it_isnt_the_usual_one(self):
        self.assertIsNotNone(self.find("Server: http://x"))
        self.window.values["server"] = settings.DEFAULT_SERVER
        self.window.show_login()
        self.assertIsNone(self.find(f"Server: {settings.DEFAULT_SERVER}"))

    def test_the_gate_type_sets_the_pulse_and_doesnt_stay_for_the_next_gate(self):
        def of_type(kind, parent=None):
            for child in (parent or self.window).winfo_children():
                yield from [child] if isinstance(child, kind) else of_type(kind, child)

        def fields():
            gate = next(item for item in of_type(ctk.CTkSegmentedButton) if "Pedestrian" in item.cget("values"))
            return gate, next(of_type(ctk.CTkEntry))

        def choose(name, **gate):
            self.window.device = Device("actuator", name, "c", name, "192.168.1.20", "net", 1, **gate)
            self.window.detected = flasher.Detected("ESP8266", None)
            self.window.show_board()
            return fields()

        gate, pulse = choose("door")
        self.assertEqual((gate.get(), pulse.get()), ("Vehicle", "1000"))
        gate._buttons_dict["Pedestrian"].invoke()
        self.assertEqual(pulse.get(), "3000")
        self.window.detected = flasher.Detected("ESP8266", None)
        self.find("Continue").invoke()
        self.assertEqual(self.window.relay, (3000, True))
        self.assertIsNotNone(self.find("Pedestrian, 3000 ms"))
        self.window.show_board()
        gate, pulse = fields()
        self.assertEqual((gate.get(), pulse.get()), ("Pedestrian", "3000"))
        pulse.delete(0, "end")
        pulse.insert(0, "1500")
        self.window.update()
        self.assertEqual(gate.get(), "")
        gate, pulse = choose("garage")
        self.assertEqual((gate.get(), pulse.get()), ("Vehicle", "1000"))
        gate, pulse = choose("lobby", gate_type="pedestrian")
        self.assertEqual((gate.get(), pulse.get()), ("Pedestrian", "3000"))

    def test_the_wrong_board_cant_go_on(self):
        with mock.patch.object(app.flasher, "detect", return_value=flasher.Detected("ESP8266", None)):
            self.window.show_board()
            self.find("Detect board").invoke()
            self.wait(lambda: self.find("This is an ESP8266"))
        self.assertEqual(self.find("Continue").cget("state"), "disabled")

    def test_the_broker_proposed_is_this_computers_and_only_another_is_remembered(self):
        self.window.device = Device("controller", "d", "c", "Lobby", "192.168.1.10", "net", 1, True)
        self.window.detected = flasher.Detected("ESP32", None)
        for written, remembered in (("", ""), ("mqtts://broker.example.com:8883", "mqtts://broker.example.com:8883")):
            self.window.values["broker"] = written
            with mock.patch.object(app.settings, "local_broker", return_value="mqtts://192.168.1.50:8883") as local, \
                    mock.patch.object(app.provisioning, "certificate_status", return_value="ready"):
                self.window.show_board()
                self.find("Continue").invoke()
                local.assert_called_with("192.168.1.10")
            self.assertEqual(self.window.values["broker"], remembered)
            self.assertIsNotNone(self.find(written or "mqtts://192.168.1.50:8883"))

    def test_warns_before_loading_a_firmware_older_than_its_source(self):
        warning = "This firmware doesn't have the latest changes"
        self.window.show_review()
        self.assertIsNone(self.find(warning))
        old = dataclasses.replace(FIRMWARE, outdated=True)
        with mock.patch.object(app.boards, "firmware", return_value=old):
            self.window.show_review()
        self.assertIsNotNone(self.find(warning))


    def of_type(self, kind, parent=None):
        for child in (parent or self.window).winfo_children():
            yield from [child] if isinstance(child, kind) else self.of_type(kind, child)

    def test_the_language_changes_on_the_spot_and_is_remembered(self):
        self.window.show_login()
        next(self.of_type(ctk.CTkEntry)).insert("end", "m")
        self.assertIsNotNone(self.find("Sign in"))
        self.find("ES").invoke()
        self.assertIsNotNone(self.find("Entrar"))
        self.assertEqual(next(self.of_type(ctk.CTkEntry)).get(), "a@b.com")
        self.assertEqual(settings.save.call_args.args[0]["language"], "es")
        self.assertEqual(self.window.title(), "bluty · Programador")
        self.find("EN").invoke()
        self.assertIsNotNone(self.find("Sign in"))

    def test_changing_the_language_keeps_what_was_chosen(self):
        self.window.device = Device("actuator", "door", "c", "Door", "192.168.1.20", "net", 1)
        self.window.detected = flasher.Detected("ESP8266", None)
        self.window.show_board()
        pulse = next(self.of_type(ctk.CTkEntry))
        pulse.delete(0, "end")
        pulse.insert(0, "1500")
        self.find("High level").invoke()
        self.find("ES").invoke()
        self.assertEqual(next(self.of_type(ctk.CTkEntry)).get(), "1500")
        self.find("Continuar").invoke()
        self.assertEqual(self.window.relay, (1500, False))
        self.find("Solo los datos").invoke()
        self.find("EN").invoke()
        # "Everything" erases the board: it must not come back on its own.
        self.assertFalse(self.find("Only the data").cget("variable").get())

    def test_a_wrong_password_keeps_only_the_data_chosen(self):
        self.window.api.provisioning.side_effect = ApiError("wrong", "WRONG_CURRENT_PASSWORD")
        self.window._load("bad", None)
        self.wait(lambda: self.find("Only the data"))
        self.assertFalse(self.find("Only the data").cget("variable").get())

    def test_changing_the_language_doesnt_stop_the_monitor(self):
        self.window.monitor.running = True
        self.window.monitor_target = ("/dev/board", "controller")
        self.window.monitor_state = "connected"
        self.window.log.append("I (1) app: hello")
        self.window.show_monitor(keep=True)
        self.find("ES").invoke()
        self.assertIsNotNone(self.find("Conectado"))
        self.assertIn("hello", self.window._console.get("1.0", "end"))
        self.window.monitor.stop.assert_not_called()
        self.window.monitor.start.assert_not_called()


if __name__ == "__main__":
    unittest.main()
