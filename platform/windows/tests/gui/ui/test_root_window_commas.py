"""Tests for thousands commas in the main window, which are screen only."""

from __future__ import annotations

import os
from dataclasses import replace
from datetime import UTC, datetime

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest
from PySide6.QtWidgets import QApplication

from plain_text_fin_calc.adapters.history_export import (
    write_history_csv,
    write_history_text,
)
from plain_text_fin_calc.adapters.history_store import load_history
from plain_text_fin_calc.config.settings import Settings
from plain_text_fin_calc.domains.calc.history import History, HistoryEntry
from plain_text_fin_calc.domains.calc.text_tape import TextTapeFormat
from plain_text_fin_calc.ui.gui.dialogs.settings_dialog import SettingsDialog
from plain_text_fin_calc.ui.gui.views import root_window


def _app() -> QApplication:
    app = QApplication.instance()
    if app is None:
        app = QApplication([])
    return app


@pytest.fixture
def files(monkeypatch, tmp_path):
    """Point the window's history and settings files at a temporary folder."""
    _app()
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    monkeypatch.setattr(root_window, "SETTINGS_FILE", tmp_path / "settings.json")
    return tmp_path


def _press(window, *tokens: str) -> None:
    for token in tokens:
        window._on_token(token)


def _shown(window) -> str:
    return window._display._expression_label.text()


def _y(window) -> str:
    return window._display._y_label.text()


def _tape(window) -> list[str]:
    tape = window._tape._list
    return [tape.item(row).text() for row in range(tape.count())]


def _entry(expression: str, result: str) -> HistoryEntry:
    return HistoryEntry(
        expression=expression,
        result=result,
        timestamp=datetime(2026, 12, 14, 12, tzinfo=UTC),
    )


def test_typing_groups_digits_and_backspace_removes_a_digit(files):
    window = root_window.RootWindow(History())
    shown = []
    for key in "1234567.8":
        _press(window, key)
        shown.append(_shown(window))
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
    ]
    assert window._builder.symbol_list() == ["1234567.8"]

    for expected in ["1,234,567.", "1,234,567", "123,456", "12,345", "1,234"]:
        window._on_backspace()
        assert _shown(window) == expected
    assert window._builder.symbol_list() == ["1234"]
    window.close()


def test_result_and_history_show_commas_but_save_plain(files):
    window = root_window.RootWindow(History(), settings=Settings(decimal_places=2))
    _press(window, *"1234567", "+", *"1000.5")
    assert _shown(window) == "1,234,567 + 1,000.5"
    window._on_evaluate()

    assert _shown(window) == "1,235,567.50"
    assert _tape(window) == ["1,234,567 + 1,000.5 = 1,235,567.50"]
    (entry,) = window._history.entries
    assert (entry.expression, entry.result) == ("1234567 + 1000.5", "1235567.5")
    window.close()
    (saved,) = load_history(files / "history.json").entries
    assert (saved.expression, saved.result) == ("1234567 + 1000.5", "1235567.5")


def test_exponent_results_are_not_grouped(files):
    window = root_window.RootWindow(History())
    _press(window, *"10", "^", *"30")
    window._on_evaluate()
    assert _shown(window) == "1E+30"
    assert _tape(window) == ["10 ^ 30 = 1E+30"]
    window.close()


def test_rpn_x_and_y_show_commas(files):
    window = root_window.RootWindow(
        History(), settings=Settings(input_mode="rpn", decimal_places=2)
    )
    _press(window, *"12345")
    assert _shown(window) == "12,345"
    window._on_evaluate()
    _press(window, *"1000")
    assert (_shown(window), _y(window)) == ("1,000", "Y: 12,345.00")
    _press(window, "*")
    assert _shown(window) == "12,345,000.00"
    assert window._rpn.levels == ("12345000",)
    assert _tape(window) == ["12,345 * 1,000 = 12,345,000.00"]
    window.close()


def test_turning_commas_off_applies_at_once(files):
    history = History(entries=[_entry("1234 + 1", "1235")])
    window = root_window.RootWindow(history)
    _press(window, *"98765")
    assert _tape(window) == ["1,234 + 1 = 1,235"]
    assert _shown(window) == "98,765"

    window._apply_settings(replace(window._settings, commas_in_numbers=False))
    assert _tape(window) == ["1234 + 1 = 1235"]
    assert _shown(window) == "98765"

    window._apply_settings(replace(window._settings, commas_in_numbers=True))
    assert _tape(window) == ["1,234 + 1 = 1,235"]
    assert _shown(window) == "98,765"
    window.close()


def test_clicked_history_result_is_reused_at_full_precision(files):
    history = History(entries=[_entry("1234567 + 0.123", "1234567.123")])
    window = root_window.RootWindow(history, settings=Settings(decimal_places=0))
    assert _tape(window) == ["1,234,567 + 0.123 = 1,234,567"]
    window._on_result_clicked("1234567.123")
    assert window._builder.symbol_list() == ["1234567.123"]
    assert _shown(window) == "1,234,567.123"
    window.close()


def test_settings_dialog_offers_commas_next_to_decimal_places(files):
    dialog = SettingsDialog(Settings())
    assert dialog._commas_check.text() == "Commas in numbers (1,234,567.89)"
    assert dialog._commas_check.isChecked()
    assert dialog._commas_check.parent() is dialog
    dialog._commas_check.setChecked(False)
    assert dialog.selected_settings().commas_in_numbers is False

    unchecked = SettingsDialog(Settings(commas_in_numbers=False))
    assert not unchecked._commas_check.isChecked()
    assert unchecked.selected_settings().commas_in_numbers is False


def test_exports_stay_plain(tmp_path):
    history = History(entries=[_entry("1234567 + 1", "1234568")])
    csv_path = tmp_path / "history.csv"
    text_path = tmp_path / "history.txt"
    write_history_csv(history, csv_path)
    write_history_text(
        history,
        text_path,
        TextTapeFormat(date_headings=False, entry_times=False),
    )
    for path in (csv_path, text_path):
        content = path.read_text(encoding="utf-8")
        assert "1234568" in content
        assert "1,234" not in content
