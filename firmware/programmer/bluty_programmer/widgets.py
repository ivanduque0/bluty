"""The design's look (design/bluty-programmer.fig) as small customtkinter pieces."""

import ctypes
import ctypes.util
import sys

import customtkinter as ctk

from .settings import ROOT

DEEP, PRIMARY, SOFT, HERO_SOFT = "#0A6E63", "#12A594", "#E8F7F4", "#CDEFE8"
INK, INK_SOFT, INK_MUTED = "#0E1B2B", "#4A5A6A", "#8795A3"
LINE, BACKGROUND, SURFACE = "#E3EAE8", "#F4F7F6", "#FFFFFF"
WARNING, WARNING_SOFT = "#7A4B06", "#FFF4E0"
DANGER, DANGER_SOFT = "#C9353A", "#FDECEC"
CONSOLE = {"info": "#A5B6B3", "warning": "#F2B94B", "error": "#FF6B70"}
NOTES = {"ok": (SOFT, DEEP, "✓"), "info": (BACKGROUND, INK_SOFT, "i"), "warning": (WARNING_SOFT, WARNING, "!"),
         "error": (DANGER_SOFT, DANGER, "✕")}
FAMILY = "Plus Jakarta Sans"
MONO = "Menlo" if sys.platform == "darwin" else "Consolas" if sys.platform == "win32" else "DejaVu Sans Mono"


def load_fonts():
    """The app's own font, for this process only. Without it Tk falls back to the system's."""
    for path in (ROOT / "mobile" / "assets" / "fonts").glob("PlusJakartaSans-*.ttf"):
        try:
            _register_on_macos(path) if sys.platform == "darwin" else ctk.FontManager.load_font(str(path))
        except (OSError, AttributeError):
            return


def _register_on_macos(path):
    foundation = ctypes.CDLL(ctypes.util.find_library("CoreFoundation"))
    text = ctypes.CDLL(ctypes.util.find_library("CoreText"))
    foundation.CFURLCreateFromFileSystemRepresentation.restype = ctypes.c_void_p
    foundation.CFURLCreateFromFileSystemRepresentation.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_long,
                                                                   ctypes.c_bool]
    text.CTFontManagerRegisterFontsForURL.argtypes = [ctypes.c_void_p, ctypes.c_uint32, ctypes.c_void_p]
    foundation.CFRelease.argtypes = [ctypes.c_void_p]
    name = str(path).encode()
    url = foundation.CFURLCreateFromFileSystemRepresentation(None, name, len(name), False)
    if url:
        text.CTFontManagerRegisterFontsForURL(url, 1, None)  # 1: this process only
        foundation.CFRelease(url)


def font(size, bold=False):
    return ctk.CTkFont(FAMILY, size, "bold" if bold else "normal")


def box(parent, color="transparent", **options):
    return ctk.CTkFrame(parent, fg_color=color, corner_radius=options.pop("corner_radius", 0), **options)


def label(parent, text, size=15, color=INK, bold=False, **options):
    return ctk.CTkLabel(parent, text=text, font=font(size, bold), text_color=color, anchor="w", justify="left",
                        height=options.pop("height", round(size * 1.65)), **options)


class Button(ctk.CTkButton):
    """customtkinter only greys a disabled button's text: a primary one would still look ready to press."""

    primary = False

    def configure(self, **options):
        if "state" in options and self.primary:
            options["fg_color"] = LINE if options["state"] == "disabled" else DEEP
        super().configure(**options)


def button(parent, text, command, primary=False, state="normal", **options):
    look = ({"fg_color": DEEP, "hover_color": "#085A51", "text_color": SURFACE, "border_width": 0} if primary else
            {"fg_color": SURFACE, "hover_color": SOFT, "text_color": DEEP, "border_width": 1, "border_color": LINE})
    made = Button(parent, text=text, command=command, height=options.pop("height", 46), corner_radius=14,
                  width=options.pop("width", 120), font=font(15, True), text_color_disabled=INK_MUTED,
                  **{**look, **options})
    made.primary = primary
    made.configure(state=state)
    return made


def entry(parent, title, value="", secret=False):
    """A titled field. Returns its CTkEntry."""
    label(parent, title, 13, INK_SOFT).pack(fill="x", pady=(0, 6))
    field = ctk.CTkEntry(parent, height=44, corner_radius=14, border_width=1, border_color=LINE, fg_color=SURFACE,
                         text_color=INK, font=font(15), show="•" if secret else "")
    field.insert(0, value)
    field.pack(fill="x", pady=(0, 16))
    field.bind("<FocusIn>", lambda *_: field.configure(border_color=PRIMARY), add="+")
    field.bind("<FocusOut>", lambda *_: field.configure(border_color=LINE), add="+")
    return field


def checkbox(parent, text, checked=False):
    box_ = ctk.CTkCheckBox(parent, text=text, font=font(14), text_color=INK, fg_color=DEEP, hover_color=PRIMARY,
                           border_color=INK_MUTED, border_width=2, checkbox_width=20, checkbox_height=20, corner_radius=6)
    if checked:
        box_.select()
    return box_


def menu(parent, values, command=None, width=200):
    """Returns the menu; place its `outline`, the border customtkinter's menu doesn't have."""
    outline = ctk.CTkFrame(parent, fg_color=SURFACE, corner_radius=14, border_width=1, border_color=LINE)
    made = ctk.CTkOptionMenu(outline, values=values, command=command, width=width, height=38, corner_radius=11,
                             fg_color=SURFACE, button_color=SURFACE, button_hover_color=SOFT, text_color=INK,
                             text_color_disabled=INK_MUTED, dropdown_fg_color=SURFACE, dropdown_text_color=INK,
                             dropdown_hover_color=SOFT, font=font(14), dropdown_font=font(14), dynamic_resizing=False,
                             anchor="w")
    made.pack(fill="x", padx=3, pady=3)
    made.outline = outline
    return made


def segmented(parent, values, command=None, height=44):
    return ctk.CTkSegmentedButton(parent, values=values, command=command, height=height, corner_radius=14, border_width=4,
                                  fg_color=LINE, selected_color=SURFACE, selected_hover_color=SURFACE,
                                  unselected_color=LINE, unselected_hover_color=SOFT, text_color=DEEP,
                                  font=font(14, True))


def card(parent, title, color=SURFACE):
    """A titled card. Returns the frame its content goes in."""
    outer = ctk.CTkFrame(parent, fg_color=color, corner_radius=18, border_width=1, border_color=LINE)
    inner = box(outer)
    inner.pack(fill="both", expand=True, padx=24, pady=22)
    label(inner, title, 18, bold=True).pack(fill="x", pady=(0, 18))
    inner.outer = outer
    return inner


def note(parent, kind, title, detail=""):
    background, color, mark = NOTES[kind]
    frame = ctk.CTkFrame(parent, fg_color=background, corner_radius=14)
    ctk.CTkLabel(frame, text=mark, font=font(15, True), text_color=color, width=20).pack(side="left", padx=(16, 10))
    texts = box(frame)
    texts.pack(side="left", fill="x", expand=True, padx=(0, 16), pady=12)
    label(texts, title, 14, color, True, wraplength=360).pack(fill="x")
    if detail:
        label(texts, detail, 14, color, wraplength=360).pack(fill="x", pady=(4, 0))
    return frame


def clear(frame):
    for child in frame.winfo_children():
        child.destroy()


class Console(ctk.CTkTextbox):
    """The dark box with what a board or esptool prints."""

    MAX_LINES = 5000

    def __init__(self, parent, size=12):
        super().__init__(parent, fg_color=INK, text_color=CONSOLE["info"], corner_radius=18, border_spacing=14,
                         font=ctk.CTkFont(MONO, size), wrap="word", scrollbar_button_color=INK_SOFT)
        for name, color in CONSOLE.items():
            self.tag_config(name, foreground=color)
        self.configure(state="disabled")

    def add(self, lines, level, follow=True):
        """`lines` at once: a chatty board must not freeze the window."""
        self.configure(state="normal")
        for line in lines:
            self.insert("end", line + "\n", level(line))
        extra = int(self.index("end-1c").split(".")[0]) - 1 - self.MAX_LINES
        if extra > 0:
            self.delete("1.0", f"{extra + 1}.0")
        self.configure(state="disabled")
        if follow:
            self.see("end")

    def empty(self):
        self.configure(state="normal")
        self.delete("1.0", "end")
        self.configure(state="disabled")
