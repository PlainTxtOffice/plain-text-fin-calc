"""Presentation-only formatting for calculator results."""

from __future__ import annotations

import re
from decimal import ROUND_HALF_UP, InvalidOperation
from decimal import Decimal as D
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from plain_text_fin_calc.domains.calc.history import HistoryEntry
    from plain_text_fin_calc.domains.calc.rpn_stack import RpnStack

MAX_DECIMAL_PLACES = 6
# Stack level names for text output, X first.
_LEVEL_NAMES = ("X", "Y", "Z", "T")
# Digits in a group of thousands.
_GROUP_SIZE = 3
# A plain number: an optional sign, whole digits, and an optional fraction,
# which may be only the "." being typed.
_PLAIN_NUMBER = re.compile(r"([+-]?)(\d+)(\.\d*)?")
# A number inside longer text, with any exponent, so 1E+1000 is found whole
# and left alone. The sign is not part of it: in "5 - 1234" the minus is an
# operator.
_NUMBER_IN_TEXT = re.compile(r"(?<![\w.])\d+(?:\.\d*)?(?:[Ee][+-]?\d+)?")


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


def group_thousands(number: str) -> str:
    """Put a comma between every three digits of a number's whole part.

    For display only, after any rounding: 1234567.8901 shows as
    1,234,567.8901. The sign, the fraction digits, and a trailing "." being
    typed are kept. Always a comma, whatever the Windows region settings.
    Anything that is not a plain number, such as 1E+30, comes back
    unchanged.
    """
    match = _PLAIN_NUMBER.fullmatch(number)
    if match is None:
        return number
    sign, whole, fraction = match.groups()
    groups: list[str] = []
    while len(whole) > _GROUP_SIZE:
        groups.insert(0, whole[-_GROUP_SIZE:])
        whole = whole[:-_GROUP_SIZE]
    groups.insert(0, whole)
    return f"{sign}{','.join(groups)}{fraction or ''}"


def group_numbers_in_text(text: str) -> str:
    """Group the thousands of every number in a line of display text.

    Used for expressions and history lines such as ``1234 + 5 = 1239``.
    Neighbouring digits form one number, so a number shown joined from
    several pieces is grouped as a whole. Numbers with an exponent are left
    as they are.
    """
    return _NUMBER_IN_TEXT.sub(
        lambda found: group_thousands(found.group()),
        text,
    )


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
