"""The export suggests the same file name as Android's export."""

from __future__ import annotations

import os
from datetime import UTC, datetime
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest
from PySide6.QtWidgets import QApplication

from plain_text_fin_calc.config.settings import Settings
from plain_text_fin_calc.domains.calc.history import History, HistoryEntry
from plain_text_fin_calc.ui.gui.views import root_window

TEXT_FILTER = "Plain Text History (*.txt)"
CSV_FILTER = "CSV Files (*.csv)"


def _app() -> QApplication:
    app = QApplication.instance()
    if app is None:
        app = QApplication([])
    return app


def _window(monkeypatch, tmp_path) -> root_window.RootWindow:
    _app()
    monkeypatch.setattr(root_window, "EXPORTS_DIR", tmp_path / "exports")
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    monkeypatch.setattr(root_window, "SETTINGS_FILE", tmp_path / "settings.json")
    history = History(
        entries=[
            HistoryEntry(
                expression="1 + 1",
                result="2",
                timestamp=datetime.now(tz=UTC),
            ),
        ],
    )
    return root_window.RootWindow(history, settings=Settings())


def test_export_dialog_suggests_the_android_file_name(monkeypatch, tmp_path):
    window = _window(monkeypatch, tmp_path)
    suggested: list[str] = []

    def cancel(_parent, _title, directory, _filters):
        suggested.append(directory)
        return "", ""

    monkeypatch.setattr(root_window.QFileDialog, "getSaveFileName", cancel)
    window._menus.export_history_action.trigger()

    assert root_window.EXPORT_FILE_STEM == "plain-text-fin-calc-history"
    assert suggested == [str(tmp_path / "exports" / "plain-text-fin-calc-history")]
    window.close()


@pytest.mark.parametrize(
    ("chosen_filter", "file_name"),
    [
        (CSV_FILTER, "plain-text-fin-calc-history.csv"),
        (TEXT_FILTER, "plain-text-fin-calc-history.txt"),
    ],
)
def test_accepting_the_suggestion_saves_under_that_name(
    monkeypatch, tmp_path, chosen_filter, file_name
):
    window = _window(monkeypatch, tmp_path)
    exports = tmp_path / "exports"
    exports.mkdir()

    def accept(_parent, _title, directory, _filters):
        return directory, chosen_filter

    monkeypatch.setattr(root_window.QFileDialog, "getSaveFileName", accept)
    window._menus.export_history_action.trigger()

    assert [path.name for path in exports.iterdir()] == [file_name]
    assert Path(exports / file_name).read_text(encoding="utf-8").strip()
    window.close()
