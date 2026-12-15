"""Launch the packaged GUI by default while preserving explicit CLI options.

Nuitka compiles this file. It goes through the package's ``main`` so the
uninstaller's ``--remove-user-data`` run reaches the data removal.
"""

import sys

from plain_text_fin_calc.main import main

if __name__ == "__main__":
    sys.exit(main(sys.argv[1:] or ["--gui"]))
