"""Tests for saving and loading the Commas in numbers setting."""

from __future__ import annotations

import json

import pytest

from plain_text_fin_calc.adapters.settings_store import load_settings, write_settings
from plain_text_fin_calc.config.settings import Settings


def test_commas_are_on_by_default():
    assert Settings().commas_in_numbers is True


def test_old_settings_file_without_the_key_reads_as_on(tmp_path):
    path = tmp_path / "settings.json"
    path.write_text('{"decimal_places": 2, "theme": "dark"}', encoding="utf-8")
    settings = load_settings(path)
    assert settings.commas_in_numbers is True
    assert settings.decimal_places == 2


@pytest.mark.parametrize("raw", ["null", '"off"', "0", '"false"'])
def test_invalid_saved_value_reads_as_on(tmp_path, raw):
    path = tmp_path / "settings.json"
    path.write_text(f'{{"commas_in_numbers": {raw}}}', encoding="utf-8")
    assert load_settings(path).commas_in_numbers is True


def test_off_is_saved_and_loaded(tmp_path):
    path = tmp_path / "settings.json"
    write_settings(Settings(commas_in_numbers=False), path)
    assert json.loads(path.read_text(encoding="utf-8"))["commas_in_numbers"] is False
    assert load_settings(path).commas_in_numbers is False
