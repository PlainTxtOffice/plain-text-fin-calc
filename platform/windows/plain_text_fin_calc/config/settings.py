"""User-configurable application settings."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Literal

from plain_text_fin_calc.domains.calc.history import (
    DEFAULT_HISTORY_CAP,
    TapeSession,
)
from plain_text_fin_calc.domains.calc.text_tape import TextTapeFormat

# "system" follows the Windows light or dark mode.
Theme = Literal["system", "light", "dark"]
THEMES: tuple[Theme, ...] = ("system", "light", "dark")
DEFAULT_THEME: Theme = "system"

InputMode = Literal["algebraic", "rpn"]
INPUT_MODES: tuple[InputMode, ...] = ("algebraic", "rpn")
DEFAULT_INPUT_MODE: InputMode = "algebraic"


@dataclass
class Settings:
    """User-configurable application settings.

    Parameters
    ----------
    decimal_places : int | None
        Decimal places shown for results; None means full precision.
    theme : Theme
        Appearance: "system" (the default, follows Windows), "light", or
        "dark".
    max_history_entries : int | None
        Maximum retained history entries; None means unlimited.
    text_tape : TextTapeFormat
        Date and time layout for plain text exports.
    input_mode : InputMode
        How calculations are entered: "algebraic" (the default) or "rpn"
        (reverse Polish notation).
    commas_in_numbers : bool
        Show a comma between every three digits of large numbers on screen,
        such as 1,234,567.89 (on by default). Copies, exports, and command
        line output stay plain.

    """

    decimal_places: int | None = None
    theme: Theme = DEFAULT_THEME
    max_history_entries: int | None = DEFAULT_HISTORY_CAP
    text_tape: TextTapeFormat = field(default_factory=TextTapeFormat)
    input_mode: InputMode = DEFAULT_INPUT_MODE
    active_session: TapeSession | None = None
    commas_in_numbers: bool = True
