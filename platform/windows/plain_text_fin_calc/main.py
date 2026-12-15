"""Launch the requested calculator interface."""

import sys

from plain_text_fin_calc.adapters.data_removal import (
    REMOVE_FLAG,
    run_from_uninstaller,
)
from plain_text_fin_calc.config.path_handler import ROOT_DIR, STORAGE_MODE
from plain_text_fin_calc.ui.cli.app import run_app


def main(argv: list[str] | None = None) -> int:
    """Parse launch options and run the selected interface.

    The uninstaller runs the app with ``--remove-user-data`` and the parts
    the person chose to remove. That run opens no window and starts no
    logging, so it never creates a log folder it is meant to remove.
    """
    arguments = sys.argv[1:] if argv is None else argv
    if arguments[:1] == [REMOVE_FLAG]:
        return run_from_uninstaller(
            arguments[1:],
            ROOT_DIR,
            installed=STORAGE_MODE == "installed",
        )
    return run_app(arguments)


if __name__ == "__main__":
    sys.exit(main())
