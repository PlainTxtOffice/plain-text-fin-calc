"""Tests for the About dialog."""

from __future__ import annotations

import os

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest
from PySide6.QtGui import QDesktopServices
from PySide6.QtWidgets import QApplication, QLabel, QPushButton

from plain_text_fin_calc.ui.gui.dialogs import about_dialog
from plain_text_fin_calc.ui.gui.dialogs.help_dialogs import APP_VERSION


def _app() -> QApplication:
    app = QApplication.instance()
    if app is None:
        app = QApplication([])
    return app


@pytest.fixture
def opened(monkeypatch) -> list[str]:
    urls: list[str] = []

    def open_url(url) -> bool:
        urls.append(url.toString())
        return True

    monkeypatch.setattr(QDesktopServices, "openUrl", open_url)
    return urls


def test_shows_name_and_version():
    _app()
    dialog = about_dialog.AboutDialog()

    assert dialog.windowTitle() == "About PlainTextFinCalc"
    assert dialog.findChild(QLabel, "aboutName").text() == "PlainTextFinCalc"
    assert dialog.findChild(QLabel, "aboutVersion").text() == (
        f"Version {APP_VERSION}"
    )


def test_rows_follow_the_house_order():
    _app()
    dialog = about_dialog.AboutDialog()

    labels = [
        button.text().replace("&", "")
        for button in dialog.findChildren(QPushButton)
        if button.objectName().startswith("about")
    ]
    assert labels == [
        "Website",
        "Privacy Policy",
        "Terms of Service",
        "User Manual",
        "Send Feedback...",
    ]


def test_link_buttons_open_the_app_pages(opened):
    _app()
    dialog = about_dialog.AboutDialog()

    for name in (
        "aboutWebsiteButton",
        "aboutPrivacyButton",
        "aboutTermsButton",
        "aboutManualButton",
    ):
        dialog.findChild(QPushButton, name).click()

    assert opened == [
        "https://plaintxtoffice.com/apps/plain-text-fin-calc/",
        "https://plaintxtoffice.com/apps/plain-text-fin-calc/privacy/",
        "https://plaintxtoffice.com/apps/plain-text-fin-calc/terms/",
        "https://github.com/PlainTxtOffice/plain-text-fin-calc/blob/main/docs/"
        "USER_MANUAL.md",
    ]
    assert dialog.error_label.isHidden()


def test_failed_link_says_where_to_go(monkeypatch):
    _app()
    monkeypatch.setattr(QDesktopServices, "openUrl", lambda _url: False)
    dialog = about_dialog.AboutDialog()

    dialog.findChild(QPushButton, "aboutTermsButton").click()

    assert not dialog.error_label.isHidden()
    assert about_dialog.TERMS_URL in dialog.error_label.text()


def test_send_feedback_opens_the_feedback_dialog(monkeypatch):
    _app()
    calls: list[tuple[str, str]] = []
    monkeypatch.setattr(
        about_dialog.feedback,
        "show_feedback_dialog",
        lambda _parent, app_name, distribution: calls.append(
            (app_name, distribution)
        ),
    )
    dialog = about_dialog.AboutDialog()

    dialog.findChild(QPushButton, "aboutFeedbackButton").click()

    assert calls == [("PlainTextFinCalc", "fin-calc")]
