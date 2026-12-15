"""Tests for removing the app's data when the uninstaller asks."""

from __future__ import annotations

import os
import runpy
import subprocess
import sys
from pathlib import Path

import pytest

from plain_text_fin_calc import main as main_module
from plain_text_fin_calc.adapters.data_removal import (
    EXIT_DONE,
    EXIT_NOT_INSTALLED,
    EXIT_USAGE,
    remove_user_data,
    run_from_uninstaller,
)

ENTRY_POINT = Path(__file__).resolve().parents[2] / "main.py"
APP_FILES = (
    "data/history.json",
    "data/settings.json",
    "logs/fin-calc.log",
    "logs/fin-calc.1.log",
    "logs/fin-calc.log.2",
    "logs/api/http.log",
    "logs/api/http.3.log",
)
EXPORT_FILES = (
    "exports/plain-text-fin-calc-history.csv",
    "exports/plain-text-fin-calc-history.txt",
    "exports/backups/old.csv",
)


def _make(root: Path, *names: str) -> None:
    for name in names:
        path = root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("x", encoding="utf-8")


def _left(root: Path) -> set[str]:
    if not root.exists():
        return set()
    return {
        path.relative_to(root).as_posix()
        for path in root.rglob("*")
        if path.is_file()
    }


@pytest.fixture
def root(tmp_path: Path) -> Path:
    folder = tmp_path / "fin-calc"
    _make(folder, *APP_FILES, *EXPORT_FILES)
    return folder


def test_neither_box_removes_nothing(root):
    assert remove_user_data(root, settings_and_history=False, exports=False) == []
    assert _left(root) == {*APP_FILES, *EXPORT_FILES}


def test_settings_and_history_alone_keeps_exports(root):
    remove_user_data(root, settings_and_history=True, exports=False)
    assert _left(root) == set(EXPORT_FILES)
    assert not (root / "data").exists()
    assert not (root / "logs").exists()
    assert root.is_dir()


def test_exports_alone_keeps_settings_and_history(root):
    remove_user_data(root, settings_and_history=False, exports=True)
    assert _left(root) == set(APP_FILES)
    assert not (root / "exports").exists()


def test_both_remove_the_data_folder(root):
    remove_user_data(root, settings_and_history=True, exports=True)
    assert not root.exists()


def test_unknown_files_and_the_folders_holding_them_stay(root):
    _make(root, "data/notes.txt", "logs/other.log", "readme.txt")
    remove_user_data(root, settings_and_history=True, exports=True)
    assert _left(root) == {"data/notes.txt", "logs/other.log", "readme.txt"}


def test_nothing_outside_the_data_folder_is_touched(tmp_path, root):
    _make(tmp_path, "history.json", "settings.json", "fin-calc.log", "a.csv")
    remove_user_data(root, settings_and_history=True, exports=True)
    assert _left(tmp_path) == {
        "history.json",
        "settings.json",
        "fin-calc.log",
        "a.csv",
    }


@pytest.mark.skipif(os.name != "nt", reason="junctions are Windows only")
def test_a_junction_in_exports_is_not_followed(tmp_path, root):
    outside = tmp_path / "outside"
    _make(outside, "keep.csv")
    link = root / "exports" / "linked"
    subprocess.run(
        ["cmd", "/c", "mklink", "/J", str(link), str(outside)],
        check=True,
        capture_output=True,
    )
    remove_user_data(root, settings_and_history=True, exports=True)
    assert (outside / "keep.csv").is_file()
    assert link.exists()


def test_missing_folder_is_fine(tmp_path):
    missing = tmp_path / "fin-calc"
    assert remove_user_data(missing, settings_and_history=True, exports=True) == []


@pytest.mark.parametrize(
    ("parts", "left"),
    [
        (["settings-and-history"], set(EXPORT_FILES)),
        (["exports"], set(APP_FILES)),
        (["settings-and-history", "exports"], set()),
    ],
)
def test_uninstaller_parts(root, parts, left):
    assert run_from_uninstaller(parts, root, installed=True) == EXIT_DONE
    assert _left(root) == left


@pytest.mark.parametrize("parts", [[], ["everything"], ["exports", "logs"]])
def test_unknown_parts_remove_nothing(root, parts):
    assert run_from_uninstaller(parts, root, installed=True) == EXIT_USAGE
    assert _left(root) == {*APP_FILES, *EXPORT_FILES}


def test_a_copy_run_from_source_removes_nothing(root):
    status = run_from_uninstaller(["exports"], root, installed=False)
    assert status == EXIT_NOT_INSTALLED
    assert _left(root) == {*APP_FILES, *EXPORT_FILES}


def test_main_sends_the_flag_to_the_removal_without_starting_an_interface(
    monkeypatch, root
):
    monkeypatch.setattr(main_module, "ROOT_DIR", root)
    monkeypatch.setattr(main_module, "STORAGE_MODE", "installed")
    monkeypatch.setattr(main_module, "run_app", lambda _args: pytest.fail("ran"))
    status = main_module.main(["--remove-user-data", "exports"])
    assert status == EXIT_DONE
    assert _left(root) == set(APP_FILES)


def test_main_from_source_never_removes_the_project_data(monkeypatch, root):
    monkeypatch.setattr(main_module, "ROOT_DIR", root)
    assert main_module.STORAGE_MODE == "development"
    status = main_module.main(["--remove-user-data", "settings-and-history"])
    assert status == EXIT_NOT_INSTALLED
    assert _left(root) == {*APP_FILES, *EXPORT_FILES}


@pytest.mark.parametrize(
    ("arguments", "expected"),
    [
        (["--remove-user-data", "exports"], ["--remove-user-data", "exports"]),
        ([], ["--gui"]),
    ],
)
def test_packaged_entry_point_goes_through_main(monkeypatch, arguments, expected):
    # Nuitka compiles the root main.py, so the uninstaller's flag must pass
    # through the package's main, not straight to the command-line parser.
    received: list[list[str]] = []
    monkeypatch.setattr(main_module, "main", lambda args: received.append(args) or 0)
    monkeypatch.setattr(sys, "argv", ["PlainTextFinCalc.exe", *arguments])
    with pytest.raises(SystemExit) as stopped:
        runpy.run_path(str(ENTRY_POINT), run_name="__main__")
    assert stopped.value.code == 0
    assert received == [expected]


def test_other_arguments_still_reach_the_interfaces(monkeypatch):
    received: list[list[str]] = []
    monkeypatch.setattr(
        main_module, "run_app", lambda args: received.append(args) or 0
    )
    assert main_module.main(["--cli"]) == 0
    assert received == [["--cli"]]
