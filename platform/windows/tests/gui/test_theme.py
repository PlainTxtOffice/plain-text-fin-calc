"""Tests for the theme module."""

from __future__ import annotations

import os

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

from PySide6.QtCore import Qt
from PySide6.QtGui import QColor, QPalette, QStyleHints
from PySide6.QtWidgets import QApplication

from plain_text_fin_calc.ui.gui.views.theme import (
    ThemeColors,
    apply_theme,
    get_theme,
    resolve_theme_name,
)


def _app() -> QApplication:
    app = QApplication.instance()
    if app is None:
        app = QApplication([])
    return app


class TestGetTheme:
    """Tests for get_theme."""

    def test_dark_matches_legacy_palette(self):
        assert get_theme("dark").window == "#25282d"

    def test_light_differs_from_dark(self):
        assert get_theme("light").window != get_theme("dark").window

    def test_unknown_name_falls_back_to_dark(self):
        assert get_theme("neon") == get_theme("dark")

    def test_all_fields_are_hex_colors(self):
        for theme_name in ("dark", "light"):
            colors = get_theme(theme_name)
            for field_name in ThemeColors.__dataclass_fields__:
                value = getattr(colors, field_name)
                assert QColor(value).isValid(), f"{theme_name}.{field_name}"


class TestResolveThemeName:
    """Tests for resolve_theme_name."""

    def test_light_and_dark_are_kept(self):
        for scheme in (Qt.ColorScheme.Dark, Qt.ColorScheme.Light):
            assert resolve_theme_name("light", scheme) == "light"
            assert resolve_theme_name("dark", scheme) == "dark"

    def test_system_follows_windows(self):
        assert resolve_theme_name("system", Qt.ColorScheme.Dark) == "dark"
        assert resolve_theme_name("system", Qt.ColorScheme.Light) == "light"
        assert resolve_theme_name("system", Qt.ColorScheme.Unknown) == "light"

    def test_system_palette_follows_windows_mode(self, monkeypatch):
        app = _app()
        monkeypatch.setattr(
            QStyleHints, "colorScheme", lambda _hints: Qt.ColorScheme.Dark
        )
        apply_theme(app, "system")
        assert app.palette().color(QPalette.ColorRole.Window) == QColor(
            get_theme("dark").window
        )
        monkeypatch.setattr(
            QStyleHints, "colorScheme", lambda _hints: Qt.ColorScheme.Light
        )
        apply_theme(app, "system")
        assert app.palette().color(QPalette.ColorRole.Window) == QColor(
            get_theme("light").window
        )
        apply_theme(app, "dark")  # restore for other tests sharing the app


class TestApplyTheme:
    """Tests for apply_theme."""

    def test_sets_fusion_style(self):
        app = _app()
        apply_theme(app, "dark")
        assert app.style().objectName() == "fusion"

    def test_dark_palette_window_color(self):
        app = _app()
        apply_theme(app, "dark")
        color = app.palette().color(QPalette.ColorRole.Window)
        assert color == QColor("#25282d")

    def test_light_palette_window_color(self):
        app = _app()
        apply_theme(app, "light")
        color = app.palette().color(QPalette.ColorRole.Window)
        assert color == QColor(get_theme("light").window)
        apply_theme(app, "dark")  # restore for other tests sharing the app
