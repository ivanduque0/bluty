"""The packaged program's start (bluty-programmer.spec). From the source, use `python -m bluty_programmer`."""

import sys

from bluty_programmer.executable import main

if __name__ == "__main__":
    sys.exit(main())
