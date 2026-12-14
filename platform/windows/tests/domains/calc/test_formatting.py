"""Tests for presentation-only result formatting."""

from __future__ import annotations

from datetime import UTC, datetime

from plain_text_fin_calc.domains.calc.formatting import (
    format_history_line,
    format_result,
    format_stack_lines,
)
from plain_text_fin_calc.domains.calc.history import HistoryEntry
from plain_text_fin_calc.domains.calc.rpn_stack import RpnStack


class TestFormatResult:
    """Tests for format_result."""

    def test_none_returns_unchanged(self):
        assert format_result("3.14159", None) == "3.14159"

    def test_rounds_to_places(self):
        assert format_result("3.14159", 2) == "3.14"

    def test_rounds_half_up(self):
        assert format_result("2.5", 0) == "3"
        assert format_result("3.5", 0) == "4"
        assert format_result("2.345", 2) == "2.35"
        assert format_result("0.125", 2) == "0.13"

    def test_rounds_negative_half_away_from_zero(self):
        assert format_result("-2.345", 2) == "-2.35"
        assert format_result("-2.5", 0) == "-3"

    def test_below_half_rounds_down(self):
        assert format_result("2.3449", 2) == "2.34"
        assert format_result("-2.3449", 2) == "-2.34"

    def test_pads_shorter_values(self):
        assert format_result("2", 2) == "2.00"

    def test_zero_places_drops_fraction(self):
        assert format_result("7.9", 0) == "8"

    def test_non_numeric_returned_unchanged(self):
        assert format_result("oops", 2) == "oops"

    def test_huge_exponent_returned_unchanged(self):
        # quantize on a value like 1E+100 raises InvalidOperation;
        # the helper must fall back to the raw string.
        assert format_result("1E+100", 2) == "1E+100"


class TestFormatHistoryLine:
    """Tests for format_history_line."""

    def test_rounds_result_without_changing_entry(self):
        entry = HistoryEntry("1 / 3", "0.3333333", datetime.now(tz=UTC))
        assert format_history_line(entry, 2) == "1 / 3 = 0.33"
        assert entry.result == "0.3333333"

    def test_full_precision_keeps_stored_result(self):
        entry = HistoryEntry("0.1+0.2", "0.3", datetime.now(tz=UTC))
        assert format_history_line(entry, None) == "0.1+0.2 = 0.3"

    def test_rounds_half_up_without_changing_entry(self):
        entry = HistoryEntry("4.69 / 2", "2.345", datetime.now(tz=UTC))
        assert format_history_line(entry, 2) == "4.69 / 2 = 2.35"
        assert entry.result == "2.345"


class TestFormatStackLines:
    """Tests for format_stack_lines."""

    def test_rounds_each_level_half_up(self):
        stack = RpnStack(levels=("-2.345", "2.345"))
        assert format_stack_lines(stack, 2) == ["Y: 2.35", "X: -2.35"]
        assert stack.levels == ("-2.345", "2.345")
