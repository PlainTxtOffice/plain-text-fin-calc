"""Parse explicit setting changes without silently correcting user input."""

from dataclasses import replace

from plain_text_fin_calc.config.settings import (
    INPUT_MODES,
    THEMES,
    Settings,
)
from plain_text_fin_calc.domains.calc.formatting import MAX_DECIMAL_PLACES
from plain_text_fin_calc.domains.calc.history import (
    MAX_HISTORY_CAP,
    MIN_HISTORY_CAP,
)


def _bounded_integer(value: str, minimum: int, maximum: int) -> int:
    if value.isascii() and value.isdecimal():
        number = int(value)
        if minimum <= number <= maximum:
            return number
    msg = f"Use a whole number from {minimum} to {maximum}."
    raise ValueError(msg)


def _on_or_off(value: str) -> bool:
    if value in {"on", "off"}:
        return value == "on"
    msg = "Commas in numbers must be on or off."
    raise ValueError(msg)


def parse_setting(settings: Settings, name: str, value: str) -> Settings:
    """Return a changed copy, rejecting unknown names and invalid values."""
    name = name.lower().replace("-", "_")
    value = value.lower()
    if name == "decimal_places":
        places = (
            None
            if value == "full"
            else _bounded_integer(value, 0, MAX_DECIMAL_PLACES)
        )
        return replace(settings, decimal_places=places)
    if name == "commas_in_numbers":
        return replace(settings, commas_in_numbers=_on_or_off(value))
    if name == "max_history_entries":
        cap = (
            None
            if value == "unlimited"
            else _bounded_integer(value, MIN_HISTORY_CAP, MAX_HISTORY_CAP)
        )
        return replace(settings, max_history_entries=cap)
    if name == "input_mode":
        for mode in INPUT_MODES:
            if value == mode:
                return replace(settings, input_mode=mode)
        msg = f"Input mode must be one of: {', '.join(INPUT_MODES)}."
        raise ValueError(msg)
    if name == "theme":
        for theme in THEMES:
            if value == theme:
                return replace(settings, theme=theme)
        msg = f"Theme must be one of: {', '.join(THEMES)}."
        raise ValueError(msg)
    msg = f"Unknown setting: {name}. Type config for available options."
    raise ValueError(msg)
