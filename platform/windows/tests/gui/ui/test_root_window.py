"""Tests for the root calculator window."""

from __future__ import annotations

import os
import time
from datetime import UTC, datetime
from pathlib import Path

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

from PySide6.QtWidgets import QApplication, QPushButton

from plain_text_fin_calc.adapters.settings_store import load_settings
from plain_text_fin_calc.domains.calc.history import History, HistoryEntry
from plain_text_fin_calc.config.settings import Settings
from plain_text_fin_calc.domains.calc.text_tape import TextTapeFormat
from plain_text_fin_calc.ui.gui.dialogs.text_export import TextExportSettings
from plain_text_fin_calc.ui.gui.views.theme import get_theme
from plain_text_fin_calc.ui.gui.views import root_window


def _app() -> QApplication:
    app = QApplication.instance()
    if app is None:
        app = QApplication([])
    return app


def test_close_waits_for_pending_history_write(monkeypatch, tmp_path):
    _app()
    writes: list[int] = []

    def write_slowly(history: History, path) -> None:
        time.sleep(0.05)
        writes.append(len(history.entries))
        path.write_text("[]", encoding="utf-8")

    monkeypatch.setattr(root_window, "write_history", write_slowly)
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")

    history = History()
    history.append(
        HistoryEntry(
            expression="1 + 1",
            result="2",
            timestamp=datetime.now(tz=UTC),
        ),
    )
    window = root_window.RootWindow(history)

    window._persist_history()
    window.close()

    assert writes == [1]
    assert window._write_pool._shutdown is True


def test_menu_bar_exposes_file_edit_and_help_menus() -> None:
    _app()
    window = root_window.RootWindow(History())

    menu_labels = {
        action.text().replace("&", "") for action in window.menuBar().actions()
    }
    action_labels = {
        action.text().replace("&", "")
        for action in window._menus.file_menu.actions()
        if not action.isSeparator()
    }

    assert menu_labels == {"File", "Edit", "Help"}
    assert action_labels == {"Start Session...", "End Session", "Export History...", "Clear History", "Exit"}


def test_export_history_action_writes_selected_csv(
    monkeypatch, tmp_path
) -> None:
    _app()
    writes: list[tuple[int, Path]] = []
    export_path = tmp_path / "history.csv"
    history = History(
        entries=[
            HistoryEntry(
                expression="1 + 1",
                result="2",
                timestamp=datetime.now(tz=UTC),
            ),
        ],
    )

    def select_export_path(*_args, **_kwargs):
        return str(export_path), "CSV Files (*.csv)"

    def write_export(selected_history: History, selected_path: Path) -> None:
        writes.append((len(selected_history.entries), selected_path))

    monkeypatch.setattr(
        root_window.QFileDialog,
        "getSaveFileName",
        select_export_path,
    )
    monkeypatch.setattr(root_window, "write_history_csv", write_export)
    window = root_window.RootWindow(history, settings=Settings(theme="dark"))

    window._menus.export_history_action.trigger()

    assert writes == [(1, export_path)]
    assert window.statusBar().currentMessage() == (
        f"Exported history to {export_path}"
    )
    assert "#d6dde8" in window.statusBar().styleSheet()
    assert "#ff6b6b" not in window.statusBar().styleSheet()
    assert window._display._status_label.text() == ""


def test_settings_preview_and_text_export_after_restart(monkeypatch, tmp_path):
    _app()
    path = tmp_path / "budget"
    settings_file = tmp_path / "settings.json"
    monkeypatch.setattr(root_window, "SETTINGS_FILE", settings_file)
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    monkeypatch.setattr(
        root_window.QFileDialog, "getSaveFileName",
        lambda *_: (str(path), "Plain Text History (*.txt)"),
    )
    ts = datetime(2026, 11, 22, 9, 14).astimezone(UTC)
    history = History([HistoryEntry(str(i), str(i), ts) for i in range(6)])
    window = root_window.RootWindow(history)

    def choose_format(settings_dialog):
        dialog = settings_dialog._text_export
        preview = dialog._preview.toPlainText
        assert preview().startswith("2026-11-22\n09:14  0 = 0")
        assert "5 = 5" not in preview()
        dialog._dates.setChecked(False)
        assert preview().startswith("09:14  0 = 0")
        dialog._times.setChecked(False)
        assert preview().startswith("0 = 0")
        dialog._dates.setChecked(True)
        assert preview().startswith("2026-11-22\n0 = 0")
        assert dialog._zone.isEnabled()
        assert not dialog._clock.isEnabled()
        dialog._times.setChecked(True)
        dialog._zone.setCurrentIndex(dialog._zone.findData("UTC"))
        dialog._date_format.setCurrentText("MM/DD/YYYY")
        dialog._clock.setCurrentIndex(dialog._clock.findData(True))
        dialog._seconds.setChecked(True)
        dialog._offset.setChecked(True)
        assert preview().startswith(expected_heading + "\n" + expected_time)
        return root_window.QDialog.DialogCode.Accepted

    expected_heading = ts.strftime("%m/%d/%Y")
    expected_time = ts.strftime("%I:%M:%S").lstrip("0")
    expected_time += (" AM" if ts.hour < 12 else " PM") + " UTC+00:00"
    monkeypatch.setattr(root_window.SettingsDialog, "exec", choose_format)
    window._menus.settings_action.trigger()
    window.close()
    window = root_window.RootWindow(history, load_settings(settings_file))

    def cancel_edits(settings_dialog):
        options = settings_dialog._text_export
        assert options._dates.isChecked()
        assert options._times.isChecked()
        assert options._zone.currentData() == "UTC"
        assert options._clock.currentData() is True
        assert options._seconds.isChecked()
        assert options._offset.isChecked()
        options._times.setChecked(False)
        return root_window.QDialog.DialogCode.Rejected

    monkeypatch.setattr(root_window.SettingsDialog, "exec", cancel_edits)
    window._menus.settings_action.trigger()
    window._menus.export_history_action.trigger()
    assert path.with_suffix(".txt").read_bytes() == (
        expected_heading + "\n" + "".join(
            f"{expected_time}  {i} = {i}\n" for i in range(6)
        )
    ).encode("utf-8")
    assert str(path.with_suffix(".txt")) in window.statusBar().currentMessage()
    window.close()


def test_text_export_checks_existing_file_after_adding_suffix(monkeypatch, tmp_path):
    _app()
    path = tmp_path / "budget"
    target = path.with_suffix(".txt")
    target.write_bytes(b"existing tape")
    monkeypatch.setattr(
        root_window.QFileDialog, "getSaveFileName",
        lambda *_: (str(path), "Plain Text History (*.txt)"),
    )

    def decline_replace(_parent, _title, message, *_):
        assert str(target) in message
        return root_window.QMessageBox.StandardButton.No

    monkeypatch.setattr(root_window.QMessageBox, "question", decline_replace)
    window = root_window.RootWindow(_history_with_one_entry())
    window._menus.export_history_action.trigger()
    assert target.read_bytes() == b"existing tape"
    assert window.statusBar().currentMessage() == ""
    window.close()


def test_settings_dialog_ok_applies_and_persists(monkeypatch, tmp_path):
    _app()
    settings_file = tmp_path / "settings.json"
    monkeypatch.setattr(root_window, "SETTINGS_FILE", settings_file)
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")

    ts = datetime.now(tz=UTC)
    history = History(
        entries=[
            HistoryEntry(expression=str(i), result=str(i), timestamp=ts)
            for i in range(5)
        ],
    )
    window = root_window.RootWindow(history)

    new_settings = Settings(
        decimal_places=2,
        theme="light",
        max_history_entries=2,
    )

    class FakeDialog:
        def __init__(self, settings, parent=None, *, entries):
            pass

        def exec(self):
            return root_window.QDialog.DialogCode.Accepted

        def selected_settings(self):
            return new_settings

    monkeypatch.setattr(root_window, "SettingsDialog", FakeDialog)
    window._on_open_settings()

    assert window._settings == new_settings
    assert len(history.entries) == 2  # cap trimmed oldest
    assert settings_file.exists()
    window.close()


def test_settings_dialog_cancel_changes_nothing(monkeypatch, tmp_path):
    _app()
    settings_file = tmp_path / "settings.json"
    monkeypatch.setattr(root_window, "SETTINGS_FILE", settings_file)

    window = root_window.RootWindow(History())
    original = window._settings

    class FakeDialog:
        def __init__(self, settings, parent=None, *, entries):
            pass

        def exec(self):
            return root_window.QDialog.DialogCode.Rejected

        def selected_settings(self):  # pragma: no cover - must not be called
            raise AssertionError("selected_settings called on cancel")

    monkeypatch.setattr(root_window, "SettingsDialog", FakeDialog)
    window._on_open_settings()

    assert window._settings == original
    assert not settings_file.exists()
    window.close()


def test_startup_trims_history_to_cap():
    _app()
    ts = datetime.now(tz=UTC)
    history = History(
        entries=[
            HistoryEntry(expression=str(i), result=str(i), timestamp=ts)
            for i in range(5)
        ],
    )
    window = root_window.RootWindow(
        history,
        settings=Settings(max_history_entries=3),
    )
    assert len(history.entries) == 3
    window.close()


def test_tape_renders_with_precision():
    _app()
    ts = datetime.now(tz=UTC)
    history = History(
        entries=[
            HistoryEntry(
                expression="1 / 3", result="0.3333333333", timestamp=ts
            ),
        ],
    )
    window = root_window.RootWindow(
        history,
        settings=Settings(decimal_places=2),
    )
    item_text = window._tape._list.item(0).text()
    assert item_text == "1 / 3 = 0.33"
    # Clicking still inserts the full-precision value.
    assert window._tape._results == ["0.3333333333"]
    window.close()


def test_enter_key_evaluation_respects_precision(monkeypatch, tmp_path):
    _app()
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    window = root_window.RootWindow(
        History(), settings=Settings(decimal_places=2)
    )
    for token in ("1", "/", "3"):
        window._on_token(token)

    from PySide6.QtCore import Qt
    from PySide6.QtGui import QKeyEvent

    event = QKeyEvent(
        QKeyEvent.Type.KeyPress,
        Qt.Key.Key_Return,
        Qt.KeyboardModifier.NoModifier,
    )
    window.keyPressEvent(event)

    assert window._display._expression_label.text() == "0.33"
    window.close()


def test_display_restyle_uses_theme_colors():
    _app()
    window = root_window.RootWindow(History())
    light = get_theme("light")
    window._display.restyle(light)
    assert light.display_bg in window._display._expression_label.styleSheet()
    window.close()


def test_windows_mode_change_restyles_only_under_system(monkeypatch):
    from PySide6.QtCore import Qt
    from PySide6.QtGui import QStyleHints

    _app()
    scheme = {"now": Qt.ColorScheme.Light}
    monkeypatch.setattr(QStyleHints, "colorScheme", lambda _hints: scheme["now"])
    window = root_window.RootWindow(History(), settings=Settings(theme="system"))
    label = window._display._expression_label
    assert get_theme("light").display_bg in label.styleSheet()

    scheme["now"] = Qt.ColorScheme.Dark
    window._on_system_scheme_changed(Qt.ColorScheme.Dark)
    assert get_theme("dark").display_bg in label.styleSheet()

    window._settings = Settings(theme="light")
    window._apply_theme_styles()
    window._on_system_scheme_changed(Qt.ColorScheme.Dark)
    assert get_theme("light").display_bg in label.styleSheet()
    window.close()
    window._settings = Settings(theme="dark")
    window._apply_theme_styles()  # restore the shared app palette


def _history_with_one_entry() -> History:
    history = History()
    history.append(
        HistoryEntry(
            expression="1 + 1",
            result="2",
            timestamp=datetime.now(tz=UTC),
        ),
    )
    return history


def test_window_title_uses_product_name():
    _app()
    window = root_window.RootWindow(History())

    assert window.windowTitle() == "PlainTextFinCalc"


def test_clear_history_asks_before_clearing(monkeypatch, tmp_path):
    _app()
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    window = root_window.RootWindow(_history_with_one_entry())
    answers = [root_window.QMessageBox.StandardButton.No]
    monkeypatch.setattr(
        root_window.QMessageBox,
        "question",
        lambda *_args: answers.pop(0),
    )

    window._on_clear_history()
    assert len(window._history.entries) == 1

    answers.append(root_window.QMessageBox.StandardButton.Yes)
    window._on_clear_history()
    assert window._history.entries == []
    window.close()


def test_failed_history_write_is_shown(monkeypatch, tmp_path):
    app = _app()

    def fail_write(history: History, path) -> None:
        message = "disk full"
        raise OSError(message)

    monkeypatch.setattr(root_window, "write_history", fail_write)
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    window = root_window.RootWindow(_history_with_one_entry())

    window._persist_history()
    window._write_pool.shutdown(wait=True)
    deadline = time.monotonic() + 2
    while "disk full" not in window.statusBar().currentMessage():
        assert time.monotonic() < deadline
        app.processEvents()

    assert window.statusBar().currentMessage() == "Saving history failed: disk full"


def test_algebraic_window_drops_trailing_zeros_and_negative_zero(
    monkeypatch, tmp_path
):
    _app()
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    window = root_window.RootWindow(History(), settings=Settings())
    for tokens, expected in (
        (("0", ".", "0", "7", "*", "1", "0", "0"), "7"),
        (("0", "*", "5", "±"), "0"),
    ):
        window._on_clear()
        for token in tokens:
            if token == "±":
                window._on_toggle_sign()
            else:
                window._on_token(token)
        window._on_evaluate()
        assert window._display._expression_label.text() == expected
        assert window._history.entries[-1].result == expected
    window.close()


def test_named_session_export_after_restart(monkeypatch, tmp_path):
    _app()
    from plain_text_fin_calc.adapters.history_store import load_history

    history_file = tmp_path / "history.json"
    settings_file = tmp_path / "settings.json"
    text_file = tmp_path / "tape.txt"
    monkeypatch.setattr(root_window, "HISTORY_FILE", history_file)
    monkeypatch.setattr(root_window, "SETTINGS_FILE", settings_file)
    monkeypatch.setattr(root_window.QInputDialog, "getText", lambda *_: (" Job ", True))
    monkeypatch.setattr(
        root_window.QFileDialog, "getSaveFileName",
        lambda *_: (str(text_file), "Plain Text History (*.txt)"),
    )
    window = root_window.RootWindow(_history_with_one_entry())
    for number in ("2", "3"):
        window._on_start_session()
        assert window._tape._list.count() == 0
        window._on_token(number)
        window._on_evaluate()
    window.close()

    window = root_window.RootWindow(load_history(history_file), load_settings(settings_file))
    assert window._session_title.text() == "Job"
    assert window._tape._results == ["3"]
    window._on_export_history()
    text = text_file.read_text(encoding="utf-8")
    assert text.startswith("Job\n\n")
    assert "3 = 3" in text
    assert "2 = 2" not in text
    window._menus.end_session_action.trigger()
    assert window._tape._results == ["2", "2", "3"]
    assert load_settings(settings_file).active_session is None
    window.close()


def test_main_window_has_no_feedback_button_but_help_menu_keeps_it():
    # The owner's decision of 2026-12-14: Send Feedback lives in Settings,
    # About, and the Help menu, not on the main window.
    _app()
    window = root_window.RootWindow(History())
    labels = [button.text() for button in window.findChildren(QPushButton)]
    assert not [label for label in labels if "Feedback" in label]
    assert window._menus.feedback_action.text() == "Send &Feedback..."
    window.close()

def test_history_dialogs_say_history_not_tape(monkeypatch, tmp_path):
    _app()
    monkeypatch.setattr(root_window, "SETTINGS_FILE", tmp_path / "settings.json")
    monkeypatch.setattr(root_window, "HISTORY_FILE", tmp_path / "history.json")
    filters: list[str] = []
    questions: list[str] = []

    def save_dialog(_parent, _title, _path, file_filter):
        filters.append(file_filter)
        return "", ""

    def ask(_parent, _title, text, *_buttons):
        questions.append(text)
        return root_window.QMessageBox.StandardButton.No

    monkeypatch.setattr(root_window.QFileDialog, "getSaveFileName", save_dialog)
    monkeypatch.setattr(root_window.QMessageBox, "question", ask)
    entry = HistoryEntry("1+1", "2", datetime(2026, 12, 14, 9, 0).astimezone(UTC))
    window = root_window.RootWindow(History([entry]))

    window._menus.export_history_action.trigger()
    window._menus.clear_history_action.trigger()

    assert filters == ["CSV Files (*.csv);;Plain Text History (*.txt)"]
    assert questions == ["Clear all history?\n\nThis removes every saved calculation."]
    assert len(window._history.entries) == 1
    # A parent keeps Qt from freeing the panel while the test holds it.
    panel = TextExportSettings(TextTapeFormat(), [entry])
    panel.setParent(window)
    assert panel._preview.accessibleName() == "History preview"