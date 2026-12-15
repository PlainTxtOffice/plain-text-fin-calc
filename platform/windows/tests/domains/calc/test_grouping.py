"""Tests for thousands commas, which are for the screen only."""

from __future__ import annotations

from datetime import UTC, datetime

import pytest

from plain_text_fin_calc.domains.calc.formatting import (
    format_result,
    group_numbers_in_text,
    group_thousands,
)
from plain_text_fin_calc.domains.calc.history import HistoryEntry
from plain_text_fin_calc.domains.calc.text_tape import (
    TextTapeFormat,
    format_text_tape,
)


@pytest.mark.parametrize(
    ("plain", "grouped"),
    [
        ("999", "999"),
        ("1000", "1,000"),
        ("-1234567.8901", "-1,234,567.8901"),
        ("1234.", "1,234."),
        ("0.12345", "0.12345"),
        ("1E+30", "1E+30"),
        ("0", "0"),
        ("-999", "-999"),
        ("100000", "100,000"),
        ("1234567890123", "1,234,567,890,123"),
        ("0.", "0."),
        ("-", "-"),
        ("", ""),
    ],
)
def test_group_thousands_cases(plain, grouped):
    assert group_thousands(plain) == grouped


def test_grouping_follows_decimal_places_rounding():
    assert group_thousands(format_result("999.996", 2)) == "1,000.00"


def test_typing_digit_by_digit_groups_each_step():
    typed = ""
    shown = []
    for key in "1234567.89":
        typed += key
        shown.append(group_thousands(typed))
    assert shown == [
        "1",
        "12",
        "123",
        "1,234",
        "12,345",
        "123,456",
        "1,234,567",
        "1,234,567.",
        "1,234,567.8",
        "1,234,567.89",
    ]


@pytest.mark.parametrize(
    ("plain", "grouped"),
    [
        ("1234 + 5678", "1,234 + 5,678"),
        ("5 - 1234567.8901", "5 - 1,234,567.8901"),
        ("-1234 * 2", "-1,234 * 2"),
        ("log ( 1000000 )", "log ( 1,000,000 )"),
        ("1E+1000 + 1234", "1E+1000 + 1,234"),
        ("2.5E-7 * 1000", "2.5E-7 * 1,000"),
        ("0.1 + 0.2 = 0.3", "0.1 + 0.2 = 0.3"),
        ("X: 1234.5", "X: 1,234.5"),
        ("1250.40 + 389.99 = 1640.39", "1,250.40 + 389.99 = 1,640.39"),
    ],
)
def test_group_numbers_in_text(plain, grouped):
    assert group_numbers_in_text(plain) == grouped


def test_text_export_stays_plain():
    entry = HistoryEntry(
        expression="1234567 + 1",
        result="1234568",
        timestamp=datetime(2026, 12, 14, 12, tzinfo=UTC),
    )
    text = format_text_tape(
        [entry],
        TextTapeFormat(date_headings=False, entry_times=False),
    )
    assert text == "1234567 + 1 = 1234568\n"
