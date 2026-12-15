"""Modal dialog for editing application settings."""

from __future__ import annotations

from typing import TYPE_CHECKING

from PySide6.QtWidgets import (
    QButtonGroup,
    QCheckBox,
    QComboBox,
    QDialog,
    QDialogButtonBox,
    QFormLayout,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QRadioButton,
    QSpinBox,
    QVBoxLayout,
)

from plain_text_fin_calc.config.settings import (
    DEFAULT_THEME,
    THEMES,
    Settings,
    Theme,
)
from plain_text_fin_calc.domains.calc.formatting import MAX_DECIMAL_PLACES
from plain_text_fin_calc.domains.calc.history import (
    DEFAULT_HISTORY_CAP,
    MAX_HISTORY_CAP,
    MIN_HISTORY_CAP,
)
from plain_text_fin_calc.ui.gui.dialogs.about_dialog import (
    APP_NAME,
    DISTRIBUTION,
    show_about_dialog,
)
from plain_text_fin_calc.ui.gui.dialogs.text_export import TextExportSettings
from plain_text_fin_calc.ui.gui.feedback import show_feedback_dialog

if TYPE_CHECKING:
    from collections.abc import Sequence

    from PySide6.QtWidgets import QWidget

    from plain_text_fin_calc.domains.calc.history import HistoryEntry

INPUT_MODE_EXPLANATION = (
    "In RPN mode, numbers go onto a stack with ENTER and each operator uses "
    "the last two numbers. Changing the input mode clears the number being "
    "entered and the stack. History is kept."
)

APPEARANCE_LABELS: dict[Theme, str] = {
    "system": "System",
    "light": "Light",
    "dark": "Dark",
}


class SettingsDialog(QDialog):
    """Edit calculator preferences and the plain text export layout.

    Parameters
    ----------
    settings : Settings
        Current settings used to pre-populate the controls.
    parent : QWidget | None
        Parent widget.

    """

    def __init__(
        self,
        settings: Settings,
        parent: QWidget | None = None,
        *,
        entries: Sequence[HistoryEntry] = (),
    ) -> None:
        """Build the dialog controls from the current settings."""
        super().__init__(parent)
        self.setWindowTitle("Settings")

        self._precision_combo = QComboBox()
        self._precision_combo.addItem("Full precision", userData=None)
        for places in range(MAX_DECIMAL_PLACES + 1):
            self._precision_combo.addItem(str(places), userData=places)
        self._precision_combo.setCurrentIndex(
            self._precision_combo.findData(settings.decimal_places),
        )

        self._commas_check = QCheckBox("Commas in numbers (1,234,567.89)", self)
        self._commas_check.setObjectName("commasInNumbers")
        self._commas_check.setChecked(settings.commas_in_numbers)

        self._input_mode_combo = QComboBox()
        self._input_mode_combo.addItem("Algebraic", userData="algebraic")
        self._input_mode_combo.addItem(
            "RPN (reverse Polish notation)",
            userData="rpn",
        )
        self._input_mode_combo.setCurrentIndex(
            self._input_mode_combo.findData(settings.input_mode),
        )
        self._input_mode_note = QLabel(INPUT_MODE_EXPLANATION)
        self._input_mode_note.setWordWrap(True)

        appearance_row = self._build_appearance_row(settings.theme)

        self._cap_spin = QSpinBox()
        self._cap_spin.setRange(MIN_HISTORY_CAP, MAX_HISTORY_CAP)
        self._cap_spin.setValue(
            settings.max_history_entries or DEFAULT_HISTORY_CAP,
        )

        self._unlimited_check = QCheckBox("Unlimited")
        self._unlimited_check.setChecked(settings.max_history_entries is None)
        self._unlimited_check.toggled.connect(self._cap_spin.setDisabled)
        self._cap_spin.setDisabled(self._unlimited_check.isChecked())

        cap_row = QHBoxLayout()
        cap_row.addWidget(self._cap_spin)
        cap_row.addWidget(self._unlimited_check)

        form = QFormLayout()
        form.addRow("Decimal places:", self._precision_combo)
        form.addRow("", self._commas_check)
        form.addRow("Input mode:", self._input_mode_combo)
        form.addRow("", self._input_mode_note)
        form.addRow("Appearance:", appearance_row)
        form.addRow("Max history entries:", cap_row)

        help_row = self._build_help_row()

        buttons = QDialogButtonBox(
            QDialogButtonBox.StandardButton.Ok
            | QDialogButtonBox.StandardButton.Cancel,
        )
        buttons.accepted.connect(self.accept)
        buttons.rejected.connect(self.reject)

        layout = QVBoxLayout(self)
        layout.addLayout(form)
        self._session = settings.active_session
        self._text_export = TextExportSettings(
            settings.text_tape,
            entries,
            self._session.name if self._session else None,
        )
        layout.addWidget(self._text_export)
        layout.addLayout(help_row)
        layout.addWidget(buttons)

    def _build_appearance_row(self, current: Theme) -> QHBoxLayout:
        """Offer System, Light, and Dark as one row of round buttons.

        - Never a dropdown (the owner's rule).
        - System is chosen when the current value matches none.
        - Each button is parented to the dialog at once: a parentless button
          held only by a layout can be freed by Python while Qt still uses it.
        """
        self._appearance = QButtonGroup(self)
        row = QHBoxLayout()
        for key, label in APPEARANCE_LABELS.items():
            choice = QRadioButton(label, self)
            choice.setObjectName(f"appearance_{key}")
            choice.setProperty("appearance", key)
            choice.setChecked(key == current)
            self._appearance.addButton(choice)
            row.addWidget(choice)
        row.addStretch()
        if self._appearance.checkedButton() is None:
            self._appearance.buttons()[0].setChecked(True)
        return row

    def _build_help_row(self) -> QHBoxLayout:
        """Offer Send Feedback and About, as every app's settings do."""
        self._feedback_button = QPushButton("Send &Feedback...", self)
        self._feedback_button.setObjectName("settingsFeedbackButton")
        self._feedback_button.clicked.connect(
            lambda: show_feedback_dialog(self, APP_NAME, DISTRIBUTION),
        )
        self._about_button = QPushButton("&About...", self)
        self._about_button.setObjectName("settingsAboutButton")
        self._about_button.clicked.connect(lambda: show_about_dialog(self))
        row = QHBoxLayout()
        row.addWidget(self._feedback_button)
        row.addWidget(self._about_button)
        row.addStretch()
        return row

    def selected_appearance(self) -> Theme:
        """Return the chosen appearance, "system" if none is chosen."""
        chosen = self._appearance.checkedButton()
        key = chosen.property("appearance") if chosen else None
        for name in THEMES:
            if key == name:
                return name
        return DEFAULT_THEME

    def selected_settings(self) -> Settings:
        """Return a Settings built from the current control values."""
        max_entries = (
            None
            if self._unlimited_check.isChecked()
            else self._cap_spin.value()
        )
        return Settings(
            decimal_places=self._precision_combo.currentData(),
            commas_in_numbers=self._commas_check.isChecked(),
            active_session=self._session,
            theme=self.selected_appearance(),
            max_history_entries=max_entries,
            text_tape=self._text_export.selected_format(),
            input_mode=self._input_mode_combo.currentData(),
        )
