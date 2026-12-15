"""The command line keeps numbers plain and lists the commas setting."""

import pytest
from typer.testing import CliRunner

from plain_text_fin_calc.adapters.settings_store import load_settings
from plain_text_fin_calc.application import session as session_module
from plain_text_fin_calc.application import startup
from plain_text_fin_calc.application.session import CalculatorSession
from plain_text_fin_calc.config.settings import Settings
from plain_text_fin_calc.domains.calc.history import History
from plain_text_fin_calc.ui.cli.app import app


@pytest.fixture
def session(monkeypatch, tmp_path):
    calculator = CalculatorSession(
        History(), Settings(), tmp_path / "history.json",
        tmp_path / "settings.json",
    )
    monkeypatch.setattr(startup, "configure_logging", lambda: None)
    monkeypatch.setattr(startup, "load_session", lambda: calculator)
    monkeypatch.setattr(session_module, "HISTORY_FILE", calculator.history_path)
    monkeypatch.setattr(session_module, "SETTINGS_FILE", calculator.settings_path)
    return calculator


def test_command_line_output_stays_plain_with_commas_on(session):
    assert session.settings.commas_in_numbers is True
    result = CliRunner().invoke(
        app, ["--cli"], input="1234567*1000\nhistory\nexit\n",
    )
    assert result.exit_code == 0, result.output
    assert "1234567000\n" in result.stdout
    assert "1234567*1000 = 1234567000" in result.stdout
    assert "1,234" not in result.stdout


def test_config_lists_and_changes_commas(session):
    result = CliRunner().invoke(
        app, ["--cli"], input="config\nconfig commas_in_numbers off\nexit\n",
    )
    assert result.exit_code == 0, result.output
    assert "commas_in_numbers = on" in result.stdout
    assert "commas_in_numbers = off" in result.stdout
    assert "config commas_in_numbers <on|off>" in result.stdout
    assert load_settings(session.settings_path).commas_in_numbers is False


def test_config_rejects_other_comma_values(session):
    result = CliRunner().invoke(
        app, ["--cli"], input="config commas_in_numbers yes\nexit\n",
    )
    assert "Commas in numbers must be on or off." in result.output
    assert not session.settings_path.exists()
