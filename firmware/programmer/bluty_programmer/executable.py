"""What the packaged program (bluty-programmer.spec) runs.

There's no Python inside it to call, but the program and the boards' provision.py run their tools as
`sys.executable -m <module>`. There `sys.executable` is the program itself, so it answers to that too.
"""

import runpy
import sys
import traceback

TOOLS = ("esptool", "esp_idf_nvs_partition_gen.nvs_partition_gen")


def main(args=None):
    args = sys.argv[1:] if args is None else args
    # The PYTHON* variables flasher.py sets do nothing here: UTF-8, and each line as soon as it's printed.
    # A program with no console may have no output at all.
    for stream in (sys.stdout, sys.stderr):
        if stream is not None:
            stream.reconfigure(encoding="utf-8", errors="replace", line_buffering=True)
    if args[:1] == ["-m"]:
        return _tool(args[1:])
    if args == ["--self-check"]:
        from .self_check import run

        return run()
    from .app import App

    App().mainloop()
    return 0


def _tool(args):
    if not args or args[0] not in TOOLS:
        raise SystemExit(f"only {' and '.join(TOOLS)} can be run")
    before, sys.argv = sys.argv, list(args)
    try:
        runpy.run_module(args[0], run_name="__main__", alter_sys=True)
    except Exception:
        # Unhandled, a program with no console would show it in a dialog and wait there.
        traceback.print_exc()
        return 1
    finally:
        sys.argv = before
    return 0
