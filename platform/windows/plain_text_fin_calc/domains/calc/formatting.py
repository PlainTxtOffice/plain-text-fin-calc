"""Presentation-only formatting for calculator results."""

from __future__ import annotations

from decimal import ROUND_HALF_UP, InvalidOperation
from decimal import Decimal as D
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from plain_text_fin_calc.domains.calc.history import HistoryEntry
    from plain_text_fin_calc.domains.calc.rpn_stack import RpnStack

MAX_DECIMAL_PLACES = 6
# Stack level names for text output, X first.
_LEVEL_NAMES = ("X", "Y", "Z", "T")


def format_result(value_str: str, decimal_places: int | None) -> str:
    """Round a result string for display without touching stored values.

    Halves round away from zero (half up), as on iOS and Android, so
    2.345 shows as 2.35 and -2.345 as -2.35 at two places.

    Parameters
    ----------
    value_str : str
        The full-precision Decimal result as a string.
    decimal_places : int | None
        Number of decimal places to show, or None for full precision.

    Returns
    -------
    str
        The rounded string, or ``value_str`` unchanged when
        ``decimal_places`` is None or the value cannot be quantized.

    """
    if decimal_places is None:
        return value_str
    try:
        value = D(value_str)
        quantum = D(1).scaleb(-decimal_places)
        return str(value.quantize(quantum, rounding=ROUND_HALF_UP))
    except InvalidOperation:
        return value_str


def format_history_line(entry: HistoryEntry, decimal_places: int | None) -> str:
    """Render a history entry as ``expression = result`` for a tape.

    The result is rounded with ``format_result``; the stored entry keeps
    full precision.
    """
    return f"{entry.expression} = {format_result(entry.result, decimal_places)}"


def format_stack_lines(
    stack: RpnStack,
    decimal_places: int | None,
) -> list[str]:
    """Render the occupied RPN stack levels, highest first and X last.

    Each line is ``<name>: <value>`` with the value rounded by
    ``format_result``; the stack keeps full precision. An empty stack gives
    an empty list. A number still being typed is not shown.
    """
    lines = [
        f"{name}: {format_result(value, decimal_places)}"
        for name, value in zip(_LEVEL_NAMES, stack.levels, strict=False)
    ]
    lines.reverse()
    return lines
