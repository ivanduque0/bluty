# PyInstaller: one bluty-programmer.exe (no console) with the texts, the fonts and both boards' firmware inside.
# Build it on Windows with build_exe.bat: PyInstaller only builds for the system it runs on.
import sys
from pathlib import Path

from PyInstaller.utils.hooks import collect_all, collect_submodules, copy_metadata

HERE = Path(SPECPATH)
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

from bluty_programmer import boards

# The same folders as in the repository: settings.py looks for them the same way.
datas = [
    (str(HERE / "bluty_programmer" / "messages"), "bluty_programmer/messages"),
    (str(ROOT / "mobile" / "assets" / "fonts"), "mobile/assets/fonts"),
    (str(ROOT / "firmware" / "controller" / "partitions.csv"), "firmware/controller"),
]
for kind in boards.BOARDS:
    # Inside the program there's no source to compare with, so an old firmware is stopped here.
    if boards.firmware(kind).outdated:
        raise SystemExit(f"firmware/{kind}/dist is outdated: run python -m bluty_programmer.make_dist {kind}")
    datas += [
        (str(ROOT / "firmware" / kind / "dist"), f"firmware/{kind}/dist"),
        (str(ROOT / "firmware" / kind / "tools" / "provision.py"), f"firmware/{kind}/tools"),
    ]

# Run by name, so PyInstaller doesn't see them; esptool reads files of its own for each chip.
binaries, hiddenimports = [], []
for package in ("esptool", "esp_pylib", "esp_idf_nvs_partition_gen"):
    found = collect_all(package)
    datas, binaries, hiddenimports = datas + found[0], binaries + found[1], hiddenimports + found[2]
# keyring picks the system's keychain through its metadata.
datas += copy_metadata("keyring")
hiddenimports += collect_submodules("keyring.backends")
# What provision.py imports: it's loaded from its file.
hiddenimports += ["argparse", "base64", "binascii", "csv", "ipaddress", "subprocess", "tempfile", "urllib.parse"]

a = Analysis([str(HERE / "launch.py")], pathex=[str(HERE)], binaries=binaries, datas=datas, hiddenimports=hiddenimports)
exe = EXE(PYZ(a.pure), a.scripts, a.binaries, a.datas, [], name="bluty-programmer", console=False, upx=False)
