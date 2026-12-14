"""Prompt for an interface only when interactive input is available."""

from __future__ import annotations

import ctypes
import sys
from typing import Literal

import typer

Interface = Literal["gui", "tui", "cli"]
_CHOICES: dict[str, Interface] = {
    "1": "gui",
    "gui": "gui",
    "2": "tui",
    "tui": "tui",
    "3": "cli",
    "cli": "cli",
}


def choose_interface() -> Interface | None:
    """Return the selected interface, or None when the user quits."""
    # A windowed build has no console to show the chooser, so it opens the
    # GUI directly, as the Start menu shortcut expects.
    if not has_console():
        return "gui"
    if not sys.stdin.isatty():
        msg = "Choose --gui, --tui, --cli, or a command; use --help for usage."
        raise typer.BadParameter(msg)
    typer.echo(
        "Choose an interface:\n"
        "  1. GUI (python -m plain_text_fin_calc.main --gui)\n"
        "  2. TUI (python -m plain_text_fin_calc.main --tui)\n"
        "  3. CLI prompt (python -m plain_text_fin_calc.main --cli)\n"
        "  q. Quit",
    )
    while True:
        choice = typer.prompt("Selection").strip().lower()
        if choice in {"q", "quit"}:
            return None
        if choice in _CHOICES:
            return _CHOICES[choice]
        typer.echo("Enter 1, 2, 3, or q.")


def has_console() -> bool:
    """Return whether a console is attached to answer the launch chooser.

    - A windowed build has no console. Its standard input is absent or the
      NUL device, which Windows reports as a terminal, so isatty cannot tell.
    """
    if sys.stdin is None:
        return False
    if sys.platform != "win32":
        return True
    return bool(ctypes.windll.kernel32.GetConsoleWindow())
