"""Compiles the firmware and leaves it ready to flash in firmware/<board>/dist/, which is committed.

    python -m bluty_programmer.make_dist [controller] [actuator]

Both without arguments. Run it after changing a firmware's source and commit dist/ with the change. It needs both
SDKs where firmware/README.md installs them, and builds in build/dist/, from sdkconfig.defaults, so it neither uses
nor touches a developer's own build and sdkconfig.
"""

import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

from .boards import source_hash
from .devices import ACTUATOR, CONTROLLER
from .settings import FIRMWARE

BUILD = Path("build") / "dist"
COMMANDS = {
    CONTROLLER: """
        . ~/.espressif/tools/activate_idf_v6.1.sh > /dev/null
        python "$IDF_PATH/tools/idf.py" -B build/dist -D SDKCONFIG=build/dist/sdkconfig -D PROJECT_VER="$VERSION" build
    """,
    # HOSTCC: see firmware/README.md. The prefix map keeps this computer's paths out of the binary.
    ACTUATOR: """
        export IDF_PATH="$HOME/esp/ESP8266_RTOS_SDK" PATH="$HOME/esp/xtensa-lx106-elf/bin:$PATH"
        . ~/esp/esp8266-venv/bin/activate
        build() {
            make "$@" HOSTCC="cc -Wno-implicit-int" BUILD_DIR_BASE="$PWD/build/dist" SDKCONFIG="$PWD/build/dist/sdkconfig" \\
                PROJECT_VER="$VERSION" EXTRA_CPPFLAGS="-fmacro-prefix-map=$IDF_PATH=sdk -fmacro-prefix-map=$PWD=."
        }
        build defconfig && build -j8
    """,
}


def write(kind, flash, images, folder=FIRMWARE):
    """Puts the images and their manifest in dist/, in place of the ones there. `flash`: mode, frequency and size."""
    dist = Path(folder) / kind / "dist"
    shutil.rmtree(dist, ignore_errors=True)
    dist.mkdir(parents=True)
    listed = []
    for offset, path in sorted(images.items()):
        shutil.copyfile(path, dist / path.name)
        listed.append({"offset": hex(offset), "file": path.name, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()})
    manifest = dict(zip(("flash_mode", "flash_freq", "flash_size"), flash), source=source_hash(kind, folder), images=listed)
    (dist / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


def make(kind):
    project = FIRMWARE / kind
    build = project / BUILD
    build.mkdir(parents=True, exist_ok=True)
    (build / "sdkconfig").unlink(missing_ok=True)  # an old one would win over sdkconfig.defaults
    # The version is the source's hash: the commit that holds this dist/ doesn't exist yet.
    environment = {**os.environ, "VERSION": source_hash(kind)[:12]}
    subprocess.run(["bash", "-c", "set -e\n" + COMMANDS[kind]], cwd=project, env=environment, check=True)
    if kind == CONTROLLER:
        plan = json.loads((build / "flasher_args.json").read_text())
        settings = plan["flash_settings"]
        flash = settings["flash_mode"], settings["flash_freq"], settings["flash_size"]
        images = {int(offset, 16): build / name for offset, name in plan["flash_files"].items()}
    else:
        # What the SDK's `make flash` writes, with sdkconfig.defaults' settings.
        flash = "dout", "40m", "1MB"
        images = {0x0: build / "bootloader" / "bootloader.bin", 0x8000: build / "partitions_singleapp.bin",
                  0x10000: build / "bluty-actuator.bin"}
    write(kind, flash, images)
    print(f"{kind}: {project / 'dist'} is ready")


if __name__ == "__main__":
    kinds = sys.argv[1:] or [CONTROLLER, ACTUATOR]
    if not set(kinds) <= set(COMMANDS):
        sys.exit("Usage: python -m bluty_programmer.make_dist [controller] [actuator]")
    for kind in kinds:
        try:
            make(kind)
        except subprocess.CalledProcessError:
            sys.exit(f"{kind}: the build failed; dist/ stays as it was")
