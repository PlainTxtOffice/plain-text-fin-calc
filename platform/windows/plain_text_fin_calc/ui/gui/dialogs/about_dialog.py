"""Show the app's icon, name, version, and links to its pages."""

from __future__ import annotations

from PySide6.QtCore import Qt, QUrl
from PySide6.QtGui import QDesktopServices
from PySide6.QtWidgets import (
    QApplication,
    QDialog,
    QDialogButtonBox,
    QLabel,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

from plain_text_fin_calc.ui.gui import feedback
from plain_text_fin_calc.ui.gui.dialogs.help_dialogs import APP_VERSION

APP_NAME = "PlainTextFinCalc"
DISTRIBUTION = "fin-calc"

WEBSITE_URL = "https://plaintxtoffice.com/apps/plain-text-fin-calc/"
PRIVACY_URL = f"{WEBSITE_URL}privacy/"
TERMS_URL = f"{WEBSITE_URL}terms/"
MANUAL_URL = (
    "https://github.com/PlainTxtOffice/plain-text-fin-calc/blob/main/docs/"
    "USER_MANUAL.md"
)
LINKS = (
    ("&Website", "aboutWebsiteButton", WEBSITE_URL),
    ("&Privacy Policy", "aboutPrivacyButton", PRIVACY_URL),
    ("&Terms of Service", "aboutTermsButton", TERMS_URL),
    ("User &Manual", "aboutManualButton", MANUAL_URL),
)
_ICON_SIZE = 64
_NAME_SCALE = 1.3
_OPEN_FAILURE = "The page couldn't be opened. Visit {url} in your browser."


def version_text(version: str) -> str:
    """Return the version line, such as ``Version 0.1.0``."""
    return f"Version {version}"


class AboutDialog(QDialog):
    """Show the app's identity and open its pages or the feedback dialog.

    - The rows follow the order every Plain Text Office app uses: Website,
      Privacy Policy, Terms of Service, User Manual, and Send Feedback.
    """

    def __init__(self, parent: QWidget | None = None) -> None:
        """Build the dialog from the app's name, version, and links."""
        super().__init__(parent)
        self.setWindowTitle(f"About {APP_NAME}")
        layout = QVBoxLayout(self)
        icon = QLabel(self)
        icon.setObjectName("aboutIcon")
        pixmap = QApplication.windowIcon().pixmap(_ICON_SIZE, _ICON_SIZE)
        icon.setPixmap(pixmap)
        icon.setVisible(not pixmap.isNull())
        layout.addWidget(icon, 0, Qt.AlignmentFlag.AlignHCenter)
        name = QLabel(APP_NAME, self)
        name.setObjectName("aboutName")
        font = name.font()
        font.setPointSizeF(font.pointSizeF() * _NAME_SCALE)
        font.setBold(True)
        name.setFont(font)
        layout.addWidget(name, 0, Qt.AlignmentFlag.AlignHCenter)
        version = QLabel(version_text(APP_VERSION), self)
        version.setObjectName("aboutVersion")
        version.setTextInteractionFlags(
            Qt.TextInteractionFlag.TextSelectableByMouse
        )
        layout.addWidget(version, 0, Qt.AlignmentFlag.AlignHCenter)
        for label, object_name, url in LINKS:
            button = QPushButton(label, self)
            button.setObjectName(object_name)
            button.setToolTip(url)
            button.clicked.connect(
                lambda _checked=False, url=url: self._open(url)
            )
            layout.addWidget(button)
        send = QPushButton("Send &Feedback...", self)
        send.setObjectName("aboutFeedbackButton")
        send.clicked.connect(self._send_feedback)
        layout.addWidget(send)
        self.error_label = QLabel(self)
        self.error_label.setObjectName("aboutError")
        self.error_label.setWordWrap(True)
        self.error_label.setStyleSheet("color: #c42b1c;")
        self.error_label.hide()
        layout.addWidget(self.error_label)
        buttons = QDialogButtonBox(QDialogButtonBox.StandardButton.Close, self)
        buttons.rejected.connect(self.reject)
        layout.addWidget(buttons)

    def _open(self, url: str) -> None:
        """Open a page in the browser, or say where to find it."""
        if QDesktopServices.openUrl(QUrl(url)):
            self.error_label.hide()
            return
        self.error_label.setText(_OPEN_FAILURE.format(url=url))
        self.error_label.show()

    def _send_feedback(self) -> None:
        """Open the feedback dialog on top of this one."""
        feedback.show_feedback_dialog(self, APP_NAME, DISTRIBUTION)


def show_about_dialog(parent: QWidget | None) -> None:
    """Show the About dialog modally and release it afterwards."""
    dialog = AboutDialog(parent)
    dialog.exec()
    dialog.deleteLater()
