"""The window: sign in → device → board and settings → load, plus the serial monitor.

Anything slow runs on another thread and answers through `_events`; only the Tk thread touches widgets.
"""

import queue
import tempfile
import threading
from collections import deque
from datetime import datetime
from pathlib import Path
from tkinter import filedialog, messagebox

import customtkinter as ctk

from . import __version__, boards, credentials, devices, flasher, i18n, provisioning, settings
from . import widgets as ui
from .api import Api, ApiError
from .devices import ACTUATOR, CONTROLLER
from .i18n import t
from .monitor import BootChecks, Monitor, level, ports

STEPS = ("device", "board", "load")
BOOT_SECONDS = 25
# How long the relay closes for each gate type of the CMS: a pedestrian door's lock needs longer than a gate
# motor's push button.
PULSES = {"vehicle": 1000, "pedestrian": 3000}
BOARD_NAMES = {"ESP32": CONTROLLER, "ESP-01": ACTUATOR}


def gate_name(pulse):
    """The type of gate a pulse is for, or "" for any other duration."""
    return next((t(f"gate.{name}") for name, value in PULSES.items() if str(value) == str(pulse)), "")


def connection(device):
    return t("connection.online") if device.online else t("connection.bluetooth")


class App(ctk.CTk):
    def __init__(self, api_factory=Api, remembered=None):
        super().__init__(fg_color=ui.BACKGROUND)
        ctk.set_appearance_mode("light")
        ui.load_fonts()
        self.geometry("1040x700")
        self.minsize(1000, 680)
        self.protocol("WM_DELETE_WINDOW", self._close)

        self._api_factory = api_factory
        self.values = remembered if remembered is not None else settings.load()
        i18n.use(self.values.get("language"))
        self.api = None
        self.contracts, self.found = [], ([], [])
        self.contract = self.device = self.port = self.detected = None
        self.kind = CONTROLLER
        self.relay = (PULSES["vehicle"], True)
        self.relay_of = None
        self.broker = self.values["broker"]
        self.flashing = False
        self.checks = None

        self._events = queue.Queue()
        self._visit = 0
        self._console = None
        self._on_line = self._on_state = None
        self._following = True
        self.monitor_target = None
        self.log = deque(maxlen=ui.Console.MAX_LINES)
        self.monitor_state = "closed"
        self.monitor = Monitor(lambda line: self._events.put(("line", line)),
                               lambda state: self._events.put(("state", state)))
        self.show_login()
        self.after(50, self._drain)

    # Threads

    def _work(self, action, done, failed):
        """Runs `action` on another thread; its answer is dropped if the person has left the screen."""
        visit = self._visit

        def run():
            try:
                result, handler = action(), done
            except (ApiError, flasher.FlashError, provisioning.ProvisioningError, boards.FirmwareMissing) as error:
                result, handler = error, failed
            except Exception as error:  # a thread's error would otherwise leave the screen waiting forever
                result, handler = RuntimeError(t("app.unexpected", error=error)), failed
            self._events.put(("call", visit, handler, result))

        threading.Thread(target=run, daemon=True).start()

    def _drain(self):
        lines = []
        for _ in range(2000):
            try:
                event = self._events.get_nowait()
            except queue.Empty:
                break
            if event[0] == "line":
                lines.append(event[1])
                continue
            self._show_lines(lines)
            lines = []
            if event[0] == "state":
                self.monitor_state = event[1]
                if self._on_state:
                    self._on_state(event[1])
            elif event[1] == self._visit:
                event[2](event[3])
        self._show_lines(lines)
        self.after(50, self._drain)

    def _show_lines(self, lines):
        if not lines:
            return
        self.log.extend(lines)
        if self._console:
            self._console.add(lines, level, self._following)
        if self._on_line:
            for line in lines:
                self._on_line(line)

    def _later(self, milliseconds, action):
        visit = self._visit
        self.after(milliseconds, lambda: action() if visit == self._visit else None)

    # Shared layout

    def _new_screen(self):
        self.title(t("app.title"))
        self._visit += 1
        self._console = self._on_line = self._on_state = None
        self._following = True
        ui.clear(self)
        self.unbind("<Return>")

    def _languages(self, parent, again, height=44):
        """The language switch, as in the CMS. `again` shows this same screen in the new language."""
        def change(name):
            self.values["language"] = name.lower()
            i18n.use(self.values["language"])
            settings.save(self.values)
            again()

        made = ui.segmented(parent, [language.upper() for language in i18n.LANGUAGES], change, height)
        made.set(i18n.current().upper())
        return made

    def _shell(self, step=None, again=None):
        """Top bar, steps, content and footer. Returns the last two. Without `again` the language can't be changed."""
        self._new_screen()
        top = ui.box(self, ui.DEEP, height=64)
        top.pack(fill="x")
        top.pack_propagate(False)
        ui.label(top, t("app.title"), 16, ui.SURFACE, True).pack(side="left", padx=32)
        style = {"fg_color": ui.DEEP, "hover_color": "#085A51", "border_width": 0, "text_color": ui.HERO_SOFT, "height": 36}
        out = ui.button(top, t("app.signOut"), self._logout, width=70, **style)
        out.pack(side="right", padx=(0, 20))
        if again:
            self.language = self._languages(top, again, 36)
            self.language.pack(side="right", padx=8)
        ui.label(top, self.values["email"], 14, ui.HERO_SOFT).pack(side="right", padx=8)
        if step is not None:
            if not self.flashing:  # it would take the port from esptool
                ui.button(top, t("app.monitor"), self.show_monitor, width=90, **style).pack(side="right", padx=8)
            self._steps(step)
        footer = ui.box(self, ui.SURFACE, height=80)
        footer.pack(side="bottom", fill="x")
        footer.pack_propagate(False)
        content = ui.box(self)
        content.pack(fill="both", expand=True, padx=32, pady=24)
        return content, footer

    def _steps(self, current):
        bar = ui.box(self, ui.SURFACE, height=56)
        bar.pack(fill="x")
        bar.pack_propagate(False)
        for number, name in enumerate(STEPS, 1):
            on, done = number == current, number < current
            ctk.CTkLabel(bar, text="✓" if done else str(number), width=26, height=26, corner_radius=13,
                         font=ui.font(13, True), fg_color=ui.DEEP if on else ui.SOFT if done else ui.LINE,
                         text_color=ui.SURFACE if on else ui.DEEP if done else ui.INK_SOFT
                         ).pack(side="left", padx=(32 if number == 1 else 12, 10))
            ui.label(bar, t(f"steps.{name}"), 14, ui.INK if on else ui.INK_SOFT, on).pack(side="left")
            if number < len(STEPS):
                ui.box(bar, ui.PRIMARY if done else ui.LINE, width=48, height=2).pack(side="left", padx=(12, 0))
        if self.device and current > 1:
            ui.label(bar, self.device.name + " · " + t(f"board.{self.device.kind}"), 14, ui.INK_SOFT
                     ).pack(side="right", padx=32)

    @staticmethod
    def _columns(content):
        content.grid_columnconfigure((0, 1), weight=1, uniform="cards")
        content.grid_rowconfigure(0, weight=1)

    def _logout(self):
        if self.flashing:
            return
        self.monitor.stop()
        api, self.api = self.api, None
        if api:
            threading.Thread(target=api.logout, daemon=True).start()
        self.contracts, self.found, self.contract, self.device = [], ([], []), None, None
        self.show_login()

    def _close(self):
        if self.flashing and not messagebox.askyesno(
                t("app.closeTitle"), t("app.closeQuestion")):
            return
        self.monitor.stop()
        self.destroy()

    # 01 Sign in

    def show_login(self, message="", keep=None):
        self._new_screen()
        brand = ui.box(self, ui.DEEP, width=420)
        brand.pack(side="left", fill="y")
        brand.pack_propagate(False)
        ui.label(brand, "bluty", 22, ui.SURFACE, True).pack(anchor="w", padx=48, pady=(48, 0))
        ui.label(brand, t("login.version", version=__version__), 13, ui.HERO_SOFT).pack(side="bottom", anchor="w", padx=48, pady=48)
        pitch = ui.box(brand)
        pitch.pack(expand=True, anchor="w", padx=48)
        ui.label(pitch, t("login.pitch"), 34, ui.SURFACE, True).pack(anchor="w")
        ui.label(pitch, t("login.pitchDetail"), 16,
                 ui.HERO_SOFT).pack(anchor="w", pady=(20, 0))

        area = ui.box(self)
        area.pack(side="left", fill="both", expand=True)
        form = ui.box(area, width=400)
        form.place(relx=0.5, rely=0.5, anchor="center")
        ui.box(form, width=400, height=1).pack()
        ui.label(form, t("login.title"), 26, bold=True, height=32).pack(fill="x")
        ui.label(form, t("login.subtitle"), 15, ui.INK_SOFT).pack(fill="x", pady=(6, 20))
        email = ui.entry(form, t("login.email"), self.values["email"])
        stored = credentials.load(self.values["server"], self.values["email"])
        password = ui.entry(form, t("login.password"), stored, secret=True)
        remember = ui.checkbox(form, t("login.remember"), bool(stored) if keep is None else keep)
        remember.pack(anchor="w", pady=(0, 12))
        problem = ui.label(form, message, 14, ui.DANGER, wraplength=390)
        problem.pack(fill="x", pady=(0, 12))

        remembered = self.values["email"]

        def other_account(*_):
            """The remembered password is one account's: another email starts without it."""
            if stored and email.get().strip() != remembered and password.get() == stored:
                password.delete(0, "end")
                remember.deselect()

        email.bind("<FocusOut>", other_account, add="+")

        def again():
            other_account()
            self.values["email"] = email.get().strip()
            self.show_login(keep=bool(remember.get()))

        languages = self._languages(area, again)
        languages.place(relx=1, x=-32, y=32, anchor="ne")

        def failed(error):
            problem.configure(text=str(error))
            enter.configure(state="normal", text=t("login.submit"))
            languages.configure(state="normal")

        def submit():
            if enter.cget("state") == "disabled":
                return
            other_account()
            if not (email.get().strip() and password.get()):
                return failed(t("login.empty"))
            self.values["email"] = email.get().strip()
            api, secret = self._api_factory(self.values["server"]), password.get()
            address, keep, server = self.values["email"], bool(remember.get()), self.values["server"]
            enter.configure(state="disabled", text=t("login.submitting"))
            languages.configure(state="disabled")
            problem.configure(text="")

            def sign_in():
                api.login(address, secret)
                contracts = api.contracts()
                # Only one that works is stored. The keychain may ask the person, so not on the Tk thread.
                try:
                    if keep:
                        credentials.save(server, address, secret)
                    elif stored:
                        credentials.forget(server)
                except credentials.CredentialsError as error:
                    return contracts, error
                return contracts, None

            def done(answer):
                self.api, (self.contracts, unsaved) = api, answer
                settings.save(self.values)
                self.show_devices()
                if unsaved:
                    title = t("login.notRemembered") if keep else t("login.notForgotten")
                    messagebox.showwarning(title, str(unsaved))

            self._work(sign_in, done, failed)

        enter = ui.button(form, t("login.submit"), submit, True, height=52)
        enter.pack(fill="x")
        if self.values["server"] != settings.DEFAULT_SERVER:
            ui.label(form, t("login.server", server=self.values["server"]), 13, ui.INK_SOFT, wraplength=390).pack(fill="x", pady=(16, 0))
        self.bind("<Return>", lambda _: submit())
        (password if self.values["email"] else email).focus()

    # 02 Device

    def show_devices(self):
        self.monitor.stop()
        self.detected = None
        content, footer = self._shell(1, self.show_devices)
        ui.button(footer, t("devices.refresh"), lambda: load()).pack(side="left", padx=32)
        forward = ui.button(footer, t("app.continue"), self.show_board, True, state="disabled")
        forward.pack(side="right", padx=32)
        if not self.contracts:
            ui.note(content, "info", t("devices.noContracts"), t("devices.noContractsDetail")).pack(fill="x")
            return
        # Two contracts can share a name: the number tells them apart.
        names = [item["name"] for item in self.contracts]
        names = [f"{name} ({i + 1})" if names.count(name) > 1 else name for i, name in enumerate(names)]
        if self.contract not in self.contracts:
            self.contract = self.contracts[0]

        filters = ui.box(content)
        filters.pack(fill="x", pady=(0, 20))
        left = ui.box(filters)
        left.pack(side="left")
        ui.label(left, t("devices.contract"), 13, ui.INK_SOFT).pack(fill="x", pady=(0, 6))
        controllers, actuators = t("devices.controllers"), t("devices.actuators")
        tabs = ui.segmented(filters, [controllers, actuators], lambda name: change_kind(name))
        tabs.set(controllers if self.kind == CONTROLLER else actuators)
        tabs.pack(side="right", anchor="s")

        def change_contract(name):
            self.contract, self.device = self.contracts[names.index(name)], None
            load()

        picker = ui.menu(left, names, change_contract, 360)
        picker.set(names[self.contracts.index(self.contract)])
        picker.outline.pack()
        ui.label(content, t("devices.hint"), 14,
                 ui.INK_SOFT).pack(side="bottom", fill="x", pady=(12, 0))
        table = ctk.CTkScrollableFrame(content, fg_color=ui.SURFACE, corner_radius=18, border_width=1, border_color=ui.LINE)
        table.pack(fill="both", expand=True)
        chosen = ctk.StringVar(value=self.device.id if self.device else "")
        request = [0]

        def change_kind(name):
            self.kind, self.device = CONTROLLER if name == controllers else ACTUATOR, None
            draw()

        def load():
            self.found = ([], [])
            request[0] += 1
            mine, contract_id = request[0], self.contract["id"]
            forward.configure(state="disabled")
            ui.clear(table)
            ui.label(table, t("devices.loading"), 15, ui.INK_SOFT).pack(anchor="w", padx=20, pady=20)

            def done(found):
                if mine == request[0]:
                    self.found = found
                    draw()

            def failed(error):
                if getattr(error, "code", None) in (401, "INVALID_REFRESH_TOKEN"):
                    self.show_login(str(error))
                elif mine == request[0]:
                    ui.clear(table)
                    ui.note(table, "error", t("devices.loadFailed"), str(error)).pack(fill="x", padx=12, pady=12)

            self._work(lambda: devices.load(self.api, contract_id), done, failed)

        def choose(device):
            self.device = device
            chosen.set(device.id)
            forward.configure(state="normal")
            for row, item in rows:
                row.configure(fg_color=ui.SOFT if item is device else "transparent")

        rows = []

        def draw():
            ui.clear(table)
            rows.clear()
            listed = self.found[0 if self.kind == CONTROLLER else 1]
            if not listed:
                ui.label(table, t("devices.empty"), 15, ui.INK_SOFT).pack(anchor="w", padx=20, pady=20)
            else:
                self._row(table, (t("devices.name"), t("devices.ip"), t("devices.network"),
                                  t("devices.connection") if self.kind == CONTROLLER else t("devices.links"),
                                  t("devices.status")), None, None, None)
            for device in listed:
                rows.append((self._row(table, (device.name, device.ip, device.network or t("devices.noNetwork"),
                                               connection(device)
                                               if device.kind == CONTROLLER else str(device.links),
                                               t(f"devices.problem.{device.problem}") if device.problem
                                               else t("devices.ready")), device, chosen, choose), device))
            again = next((item for item in listed if self.device and item.id == self.device.id and not item.problem), None)
            forward.configure(state="disabled")
            if again:
                choose(again)
            else:
                self.device = None
                chosen.set("")

        load()

    @staticmethod
    def _row(table, texts, device, chosen, choose):
        row = ctk.CTkFrame(table, fg_color="transparent", corner_radius=12)
        row.pack(fill="x", padx=4, pady=2)
        for column, weight in enumerate((3, 2, 2, 2, 2)):
            row.grid_columnconfigure(column, weight=weight, uniform="columns")
        head = device is None
        ready = not head and not device.problem
        for column, text in enumerate(texts):
            if head:
                cell = ui.label(row, text, 13, ui.INK_SOFT)
            elif column == 0:
                cell = ctk.CTkRadioButton(row, text=text, value=device.id, variable=chosen, font=ui.font(15, True),
                                          text_color=ui.INK, text_color_disabled=ui.INK_SOFT, fg_color=ui.DEEP,
                                          hover_color=ui.PRIMARY, border_color=ui.INK_MUTED, radiobutton_width=20,
                                          radiobutton_height=20, border_width_checked=6, border_width_unchecked=2,
                                          state="normal" if ready else "disabled", command=lambda: choose(device))
            elif column == 4:
                cell = ui.label(row, text, 13, ui.DEEP if ready else ui.WARNING, True)
            else:
                cell = ui.label(row, text, 14, ui.INK_SOFT)
            cell.grid(row=0, column=column, sticky="w", padx=(16 if column == 0 else 0, 8), pady=4 if head else 14)
            if ready and column:
                cell.bind("<Button-1>", lambda _: choose(device))
        if ready:
            row.bind("<Button-1>", lambda _: choose(device))
        return row

    # 03 and 04 Board and settings

    def show_board(self):
        self.monitor.stop()
        device = self.device
        board, no_port = boards.BOARDS[device.kind], t("port.none")
        content, footer = self._shell(2, lambda: again())
        self._columns(content)
        ui.button(footer, t("app.back"), self.show_devices).pack(side="left", padx=32)
        forward = ui.button(footer, t("app.continue"), lambda: advance(), True, state="disabled")
        forward.pack(side="right", padx=32)

        left = ui.card(content, t("setup.board"))
        left.outer.grid(row=0, column=0, sticky="nsew", padx=(0, 12))
        ui.label(left, t("setup.port"), 13, ui.INK_SOFT).pack(fill="x", pady=(0, 6))
        line = ui.box(left)
        line.pack(fill="x", pady=(0, 16))
        refresh = ui.button(line, t("port.search"), lambda: list_ports(), width=84, height=44)
        refresh.pack(side="right", padx=(8, 0))
        picker = ui.menu(line, [no_port], lambda name: choose_port(name))
        picker.outline.pack(side="left", fill="x", expand=True)
        if device.kind == ACTUATOR:
            ui.note(left, "warning", t("setup.actuatorMode"), t("setup.actuatorModeDetail")
                    ).pack(fill="x", pady=(0, 16))
        else:
            ui.note(left, "info", t("setup.controllerMode"), t("setup.controllerModeDetail")).pack(fill="x", pady=(0, 16))
        find = ui.button(left, t("setup.detect"), lambda: detect())
        find.pack(fill="x", pady=(0, 16))
        answer = ui.box(left, height=1)
        answer.pack(fill="x")

        right = ui.card(content, t("relay.title") if device.kind == ACTUATOR else t("broker.title"))
        right.outer.grid(row=0, column=1, sticky="nsew", padx=(12, 0))
        read_settings = self._relay_fields(right) if device.kind == ACTUATOR else self._broker_fields(right)
        problem = ui.label(right, "", 14, ui.DANGER, wraplength=400)
        problem.pack(fill="x", pady=(12, 0))

        def tell(kind, title, detail=""):
            ui.clear(answer)
            ui.note(answer, kind, title, detail).pack(fill="x")

        def choose_port(name):
            self.port = None if name == no_port else name
            self.detected = None
            ui.clear(answer)
            forward.configure(state="disabled")
            find.configure(state="normal" if self.port else "disabled")

        def list_ports():
            names = ports() or [no_port]
            picker.configure(values=names)
            keep = self.port if self.port in names else names[0]
            picker.set(keep)
            if keep != self.port or not self.detected:
                choose_port(keep)

        def busy(on):
            state = "disabled" if on else "normal"
            for control in (picker, refresh, find, self.language):
                control.configure(state=state)
            find.configure(text=t("setup.detecting") if on else t("setup.detect"))

        def detect():
            port = self.port
            busy(True)
            forward.configure(state="disabled")
            ui.clear(answer)

            def done(found):
                busy(False)
                if found.chip != board.chip:
                    return tell("error", t("setup.wrong", chip=found.chip) if found.chip else t("setup.unknown"),
                                t("setup.needs", chip=board.chip))
                self.detected = found
                forward.configure(state="normal")
                tell("ok", t("setup.detected", chip=found.chip), t("setup.memory", size=found.flash) if found.flash else "")

            def failed(error):
                busy(False)
                tell("error", t("setup.notDetected"), str(error))

            self._work(lambda: flasher.detect(port, device.kind), done, failed)

        def again():
            read_settings()  # keeps what was changed
            self.show_board()

        def advance():
            message = read_settings()
            problem.configure(text=message or "")
            if not message:
                settings.save(self.values)
                self.show_review()

        list_ports()
        if self.detected:
            forward.configure(state="normal")
            tell("ok", t("setup.detected", chip=self.detected.chip))

    def _relay_fields(self, parent):
        # The pulse is this gate's: another one starts from its type in the CMS. The active level is the module's.
        if self.relay_of != self.device.id:
            self.relay, self.relay_of = (PULSES[self.device.gate_type], self.relay[1]), self.device.id

        pulse = ctk.StringVar(value=str(self.relay[0]))
        types = {t(f"gate.{name}"): name for name in PULSES}
        low, high = t("relay.low"), t("relay.high")

        def match(*_):
            gate.set(gate_name(pulse.get().strip()))

        ui.label(parent, t("relay.gateType"), 13, ui.INK_SOFT).pack(fill="x", pady=(0, 6))
        gate = ui.segmented(parent, list(types), lambda name: pulse.set(str(PULSES[types[name]])))
        gate.pack(fill="x", pady=(0, 16))
        ui.entry(parent, t("relay.pulse")).configure(textvariable=pulse)
        pulse.trace_add("write", match)  # typed or pasted
        match()
        ui.label(parent, t("relay.activeLevel"), 13, ui.INK_SOFT).pack(fill="x", pady=(0, 6))
        side = ui.segmented(parent, [low, high])
        side.set(low if self.relay[1] else high)
        side.pack(fill="x", pady=(0, 12))
        ui.label(parent, t("relay.hint"), 14, ui.INK_SOFT).pack(fill="x")

        def read():
            text = pulse.get().strip()
            if not (text.isascii() and text.isdigit() and 100 <= int(text) <= 10000):
                return t("relay.invalid")
            self.relay = (int(text), side.get() == low)

        return read

    def _broker_fields(self, parent):
        if not self.device.online:
            ui.note(parent, "info", t("broker.notUsed"), t("broker.notUsedDetail")).pack(fill="x")
            return lambda: None
        proposed = settings.local_broker(self.device.ip)
        broker = ui.entry(parent, t("broker.address"), self.values["broker"] or proposed)
        folder = ui.entry(parent, t("broker.folder"), self.values["certs"])
        status = ui.box(parent, height=1)

        def check(_=None):
            ui.clear(status)
            found = provisioning.certificate_status(folder.get().strip(), self.device.id)
            ui.note(status, "error" if found == "missing" else "ok", t("broker.certificate"), t(f"broker.status.{found}")
                    ).pack(fill="x")

        def browse():
            path = filedialog.askdirectory(parent=self, initialdir=folder.get())
            if path:
                folder.delete(0, "end")
                folder.insert(0, path)
                check()

        ui.button(parent, t("broker.browse"), browse, height=40).pack(anchor="w", pady=(0, 16))
        status.pack(fill="x")
        folder.bind("<KeyRelease>", check)
        check()

        def read():
            address = broker.get().strip()
            values = {"broker": "" if address == proposed else address, "certs": folder.get().strip()}
            if not address.startswith("mqtts://"):
                return t("broker.invalid")
            if provisioning.certificate_status(values["certs"], self.device.id) == "missing":
                return t("broker.certificateMissing")
            self.values.update(values)
            self.broker = address

        return read

    # 05 Review

    def show_review(self, message="", all_of_it=True):
        device = self.device
        try:
            firmware, missing = boards.firmware(device.kind), ""
        except boards.FirmwareMissing as error:
            firmware, missing = None, str(error)
        content, footer = self._shell(3, lambda: self.show_review(all_of_it=everything.get()))
        self._columns(content)
        ui.button(footer, t("app.back"), self.show_board).pack(side="left", padx=32)
        ui.button(footer, t("review.submit"), lambda: submit(), True, width=150).pack(side="right", padx=32)

        left = ui.card(content, t("review.title"))
        left.outer.grid(row=0, column=0, sticky="nsew", padx=(0, 12))
        rows = [(t("devices.contract"), self.contract["name"]), (t("devices.ip"), device.ip), (t("review.wifi"), device.network)]
        if device.kind == CONTROLLER:
            rows += [(t("review.gates"), str(device.links)), (t("devices.connection"), connection(device))]
            rows += [(t("broker.address"), self.broker)] if device.online else []
        else:
            rows += [(t("devices.controllers"), str(device.links)),
                     (t("review.pulse"), ", ".join(filter(None, (gate_name(self.relay[0]), f"{self.relay[0]} ms")))),
                     (t("relay.title"), t("relay.low") if self.relay[1] else t("relay.high"))]
        rows += [(t("review.firmware"), (firmware.version or t("review.unknown")) if firmware else t("review.notAvailable"))]
        rows += [(t("review.built"), firmware.built)] if firmware and firmware.built else []
        rows += [(t("review.port"), Path(self.port).name)]
        for name, value in rows:
            line = ui.box(left)
            line.pack(fill="x", pady=(0, 14))
            ui.label(line, name, 14, ui.INK_SOFT).pack(side="left")
            ui.label(line, value, 14, bold=True, wraplength=290).pack(side="right")

        right = ui.card(content, t("review.what"))
        right.outer.grid(row=0, column=1, sticky="nsew", padx=(12, 0))
        everything = ctk.BooleanVar(value=all_of_it and firmware is not None)
        for value, title, detail in ((True, t("review.everything"), missing or t("review.everythingDetail")),
                                     (False, t("review.data"), t("review.dataDetail"))):
            option = ctk.CTkFrame(right, fg_color=ui.BACKGROUND, corner_radius=14)
            option.pack(fill="x", pady=(0, 12))
            ctk.CTkRadioButton(option, text=title, variable=everything, value=value, font=ui.font(15, True),
                               text_color=ui.INK, text_color_disabled=ui.INK_MUTED, fg_color=ui.DEEP,
                               hover_color=ui.PRIMARY, border_color=ui.INK_MUTED, radiobutton_width=20,
                               radiobutton_height=20, border_width_checked=6, border_width_unchecked=2,
                               state="disabled" if value and not firmware else "normal"
                               ).pack(anchor="w", padx=16, pady=(12, 0))
            ui.label(option, detail, 13, ui.INK_SOFT, wraplength=350).pack(anchor="w", padx=(44, 16), pady=(2, 12))
        password = ui.entry(right, t("review.password"), secret=True)
        problem = ui.label(right, message, 14, ui.DANGER, wraplength=400)
        problem.pack(fill="x")
        if firmware and firmware.outdated:
            ui.note(right, "warning", t("review.outdated"), t("review.outdatedDetail", kind=device.kind)).pack(fill="x")

        def submit():
            if not password.get():
                return problem.configure(text=t("review.passwordEmpty"))
            self._load(password.get(), firmware if everything.get() else None)

        self.bind("<Return>", lambda _: submit())
        password.focus()

    # 06 Loading

    def _load(self, password, firmware):
        self.monitor.stop()
        self.flashing = True
        self.log.clear()
        content, footer = self._shell(3)
        self._columns(content)
        content.grid_columnconfigure(1, uniform="cards")
        ui.label(footer, t("loading.keep"), 14, ui.WARNING, True).pack(side="left", padx=32)
        left = ui.card(content, t("loading.title"))
        left.outer.grid(row=0, column=0, sticky="nsew", padx=(0, 12))
        bar = ctk.CTkProgressBar(left, height=10, corner_radius=5, fg_color=ui.LINE, progress_color=ui.PRIMARY)
        bar.set(0)
        bar.pack(fill="x")
        percent = ui.label(left, t("loading.percent", value=0), 14, ui.DEEP, True)
        percent.pack(fill="x", pady=(8, 16))
        names = [t("loading.fromCms"), t("loading.image"), t("loading.everything") if firmware else t("loading.data")]
        marks = self._task_list(left, names)
        self._console = ui.Console(content)
        self._console.grid(row=0, column=1, sticky="nsew", padx=(12, 0))

        device, port, api, visit = self.device, self.port, self.api, self._visit
        broker, certs, relay = self.broker, self.values["certs"], self.relay

        def step(number):
            for index, mark in enumerate(marks):
                self._mark(mark, "ok" if index < number else "now" if index == number else "wait")

        def progress(fraction):
            bar.set(fraction)
            percent.configure(text=t("loading.percent", value=round(fraction * 100)))

        def tell(handler, value):
            self._events.put(("call", visit, handler, value))

        def log(line):
            # The bar already shows the progress: only each file's last line goes to the log.
            if not flasher.WRITING.search(line) or "100.0%" in line:
                self._events.put(("line", line))

        def load():
            data = api.provisioning(device, password)
            tell(step, 1)
            options = provisioning.relay_options(*relay) if device.kind == ACTUATOR else []
            online = provisioning.needs_mqtt(device.kind, data)
            if online:
                provisioning.ensure_certificate(certs, device.id)
                options = provisioning.mqtt_options(broker, certs, device.id)
            # Owner-only, and gone with everything in it whatever happens: the image holds the device's secrets.
            with tempfile.TemporaryDirectory(prefix="bluty-") as folder:
                image = Path(folder) / "nvs.bin"
                provisioning.build_image(device.kind, data, image, options)
                tell(step, 2)
                flasher.flash(port, device.kind, image, firmware, log,
                              lambda fraction: tell(progress, fraction))
            return online

        def done(online):
            self.flashing = False
            self.show_result(online)

        def failed(error):
            self.flashing = False
            code = getattr(error, "code", None)
            if code == "WRONG_CURRENT_PASSWORD":
                self.show_review(str(error), firmware is not None)
            elif code in (401, "INVALID_REFRESH_TOKEN"):
                self.show_login(str(error))
            else:
                self.show_failure(error)

        step(0)
        self._work(load, done, failed)

    @staticmethod
    def _task_list(parent, names):
        marks = []
        for name in names:
            line = ui.box(parent)
            line.pack(fill="x", pady=(0, 14))
            mark = ctk.CTkLabel(line, text="", width=22, font=ui.font(16, True))
            mark.pack(side="left", padx=(0, 10))
            ui.label(line, name).pack(side="left")
            mark.detail = ui.label(line, "", 14, ui.INK_SOFT)
            mark.detail.pack(side="right")
            marks.append(mark)
        return marks

    @staticmethod
    def _mark(mark, state):
        text, color = {"ok": ("✓", ui.DEEP), "now": ("●", ui.PRIMARY), "wait": ("○", ui.INK_MUTED)}[state]
        mark.configure(text=text, text_color=color)

    # 07 Result, from what the board says when it starts

    def show_result(self, online):
        device = self.device
        board = boards.BOARDS[device.kind]
        self.checks = checks = BootChecks(device.kind, online)
        content, footer = self._shell(3)
        self._columns(content)
        ui.button(footer, t("app.saveLog"), self._save_log, width=160).pack(side="left", padx=(32, 12))
        ui.button(footer, t("result.openMonitor"), lambda: self.show_monitor(keep=True), width=140).pack(side="left")
        ui.button(footer, t("result.another"), self.show_devices, True, width=200).pack(side="right", padx=32)
        left = ui.card(content, t("result.title", name=device.name))
        left.outer.grid(row=0, column=0, sticky="nsew", padx=(0, 12))
        answer = ui.box(left, height=1)
        answer.pack(fill="x", pady=(0, 18))
        marks = dict(zip(checks.names, self._task_list(left, [t(f"checks.{name}") for name in checks.names])))
        self._console = ui.Console(content)
        self._console.grid(row=0, column=1, sticky="nsew", padx=(12, 0))
        self._console.add(self.log, level)

        def tell(kind, title, detail):
            ui.clear(answer)
            ui.note(answer, kind, title, detail).pack(fill="x")

        def follow(line):
            if not checks.feed(line):
                return
            for name, mark in marks.items():
                self._mark(mark, "ok" if name in checks.details else "wait")
                mark.detail.configure(text=checks.details.get(name, ""))
            if checks.problem:
                tell("error", t("result.rejected"), checks.problem)
            elif checks.started:
                tell("ok", t("result.started"),
                     t("result.complete") if checks.complete else t("result.partial"))

        def late():
            if not checks.started and not checks.problem:
                tell("warning", t("result.late"), t("result.lateDetail"))

        for mark in marks.values():
            self._mark(mark, "wait")
        if device.kind == ACTUATOR:
            tell("warning", t("result.release"), t("result.releaseDetail"))
        else:
            tell("info", t("result.checking"), t("result.checkingDetail"))
            self._later(BOOT_SECONDS * 1000, late)
        self._on_line = follow
        self.monitor_target = (self.port, device.kind)
        self.monitor.start(self.port, board.monitor_baud, reset=device.kind == CONTROLLER)

    # 08 Failure

    def show_failure(self, error):
        content, footer = self._shell(3)
        self._columns(content)
        ui.button(footer, t("failure.changePort"), self.show_board, width=150).pack(side="left", padx=32)
        ui.button(footer, t("failure.retry"), self.show_review, True).pack(side="right", padx=32)
        left = ui.card(content, t("failure.title"))
        left.outer.grid(row=0, column=0, sticky="nsew", padx=(0, 12))
        ui.note(left, "error", str(error), t("failure.touched")
                if getattr(error, "touched", False) else t("failure.untouched")).pack(fill="x", pady=(0, 18))
        if isinstance(error, flasher.FlashError):
            mode = t("failure.actuatorMode") if self.device.kind == ACTUATOR else t("failure.controllerMode")
            for number, tip in enumerate((t("failure.cable"), t("failure.busy"), mode), 1):
                ui.label(left, f"{number}.  {tip}", 15, wraplength=400).pack(fill="x", pady=(0, 14))
        self._console = ui.Console(content)
        self._console.grid(row=0, column=1, sticky="nsew", padx=(12, 0))
        self._console.add(self.log, level)

    # 09 Monitor

    def show_monitor(self, keep=False):
        """`keep`: the port is already being read (after loading), so go on without losing a line."""
        no_port = t("port.none")
        back = self.show_board if self.device and self.port else self.show_devices
        kind = self.monitor_target[1] if keep and self.monitor_target else self.device.kind if self.device else self.kind
        content, footer = self._shell(again=lambda: self.show_monitor(keep=True))
        tools = ui.box(self, ui.SURFACE, height=76)
        tools.pack(fill="x", before=content)
        tools.pack_propagate(False)
        ui.label(tools, t("app.monitor"), 18, bold=True).pack(side="left", padx=(32, 16))
        picker = ui.menu(tools, [no_port], lambda _: connect(), 270)
        picker.outline.pack(side="left")
        ui.button(tools, t("port.search"), lambda: refresh(), width=84, height=44).pack(side="left", padx=8)
        side = ui.segmented(tools, list(BOARD_NAMES), lambda _: connect())
        side.set(next(name for name, value in BOARD_NAMES.items() if value == kind))
        side.pack(side="left")
        status = ctk.CTkLabel(tools, text="", font=ui.font(13, True), height=32, corner_radius=16)
        status.pack(side="right", padx=32)
        self._console = ui.Console(content, 13)
        self._console.pack(fill="both", expand=True)

        def show_state(state):
            background, color = {
                "connected": (ui.SOFT, ui.DEEP),
                "waiting": (ui.WARNING_SOFT, ui.WARNING),
                "closed": (ui.LINE, ui.INK_SOFT),
            }[state]
            status.configure(text=t(f"monitor.state.{state}"), fg_color=background, text_color=color)
            restart.configure(state="normal" if state == "connected" else "disabled")

        def refresh():
            names = ports() or [no_port]
            picker.configure(values=names)
            if picker.get() not in names:
                picker.set(self.port if self.port in names else names[0])
                connect()

        def connect():
            port = picker.get()
            if port == no_port:
                self.monitor.stop()
                return show_state("closed")
            self.port, self.detected = port, self.detected if port == self.port else None
            self.monitor_target = (port, BOARD_NAMES[side.get()])
            self.monitor.start(port, boards.BOARDS[BOARD_NAMES[side.get()]].monitor_baud)

        def pause():
            self._following = not self._following
            hold.configure(text=t("monitor.pause") if self._following else t("monitor.resume"))
            if self._following:
                self._console.see("end")

        def wipe():
            self.log.clear()
            self._console.empty()

        def leave():
            self.monitor.stop()
            back()

        ui.button(footer, t("monitor.leave"), leave).pack(side="left", padx=32)
        restart = ui.button(footer, t("monitor.restart"), self.monitor.reset, True, width=150)
        restart.pack(side="right", padx=(12, 32))
        hold = ui.button(footer, t("monitor.pause"), pause)
        hold.pack(side="right")
        ui.button(footer, t("app.saveLog"), self._save_log, width=160).pack(side="right", padx=12)
        ui.button(footer, t("monitor.clear"), wipe).pack(side="right")
        self._on_state = show_state
        if keep and self.monitor.running:
            picker.configure(values=sorted({*ports(), self.port}))
            picker.set(self.port)
            self._console.add(self.log, level)
            show_state(self.monitor_state)
        else:
            if keep:
                self._console.add(self.log, level)
            else:
                self.log.clear()
            show_state("closed")
            picker.set("")
            refresh()

    def _save_log(self):
        path = filedialog.asksaveasfilename(parent=self, defaultextension=".txt",
                                            initialfile=f"bluty-{datetime.now():%Y%m%d-%H%M%S}.txt")
        if path:
            try:
                Path(path).write_text("\n".join(self.log) + "\n", encoding="utf-8")
            except OSError as error:
                messagebox.showerror(t("app.saveFailed"), str(error))
