"""Verify storage selection without touching real user state."""

import tomllib
from pathlib import Path
from types import SimpleNamespace

from plain_text_fin_calc.config import path_handler, storage


def arguments(tmp_path):
    return dict(compiled=True, development_root=tmp_path / "dev",
                user_data_dir=tmp_path / "user" / "fin-calc")


def test_development_does_not_create_data(tmp_path):
    args = arguments(tmp_path)
    args["compiled"] = False
    assert storage.select_storage(**args) == (args["development_root"], "development")
    assert not args["development_root"].exists()


def test_installed_uses_per_user_storage(tmp_path):
    args = arguments(tmp_path)
    assert storage.select_storage(**args) == (args["user_data_dir"], "installed")
    assert not args["user_data_dir"].exists()


def test_storage_metadata_matches_runtime():
    project = Path(__file__).resolve().parents[2]
    config = tomllib.loads((project / "pyproject.toml").read_text(encoding="utf-8"))
    assert config["tool"]["plain_text_fin_calc"]["app-data-dir"] == path_handler.APP_DATA_DIR_NAME


def run_compiled_path_handler(bundle, executable, local, monkeypatch):
    """Load path_handler as a compiled build would, and return its names."""
    monkeypatch.setenv("LOCALAPPDATA", str(local))
    monkeypatch.setattr("sys.argv", [str(executable / "PlainTextFinCalc.exe")])
    namespace = {
        "__file__": str(bundle / "plain_text_fin_calc" / "config" / "path_handler.py"),
        "__compiled__": SimpleNamespace(containing_dir=str(executable.parent)),
    }
    source = Path(path_handler.__file__).read_text(encoding="utf-8")
    exec(compile(source, "path_handler.py", "exec"), namespace)
    return namespace


def test_compiled_build_keeps_data_per_user(tmp_path, monkeypatch):
    bundle = tmp_path / "unpacked"
    bundle.mkdir()
    # A leftover marker from an old portable copy changes nothing.
    (bundle / "portable.marker").touch()
    executable = tmp_path / "app"
    local = tmp_path / "local"
    namespace = run_compiled_path_handler(bundle, executable, local, monkeypatch)
    assert namespace["ROOT_DIR"] == local / "fin-calc"
    assert namespace["STORAGE_MODE"] == "installed"
    assert namespace["ASSETS_DIR"] == bundle / "assets"
    assert not (executable / "fin-calc-data").exists()


def test_legacy_folder_is_renamed_when_only_it_exists(tmp_path):
    legacy = tmp_path / "Fin Calc"
    (legacy / "data").mkdir(parents=True)
    (legacy / "data" / "history.json").write_text("[]", encoding="utf-8")
    current = tmp_path / "fin-calc"
    assert storage.migrate_legacy_folder(legacy, current) is True
    assert not legacy.exists()
    assert (current / "data" / "history.json").read_text(encoding="utf-8") == "[]"


def test_legacy_folder_never_overwrites_current_data(tmp_path):
    legacy = tmp_path / "Fin Calc"
    legacy.mkdir()
    current = tmp_path / "fin-calc"
    current.mkdir()
    (current / "keep.txt").write_text("current", encoding="utf-8")
    assert storage.migrate_legacy_folder(legacy, current) is False
    assert legacy.is_dir()
    assert (current / "keep.txt").read_text(encoding="utf-8") == "current"


def test_missing_legacy_folder_is_ignored(tmp_path):
    current = tmp_path / "fin-calc"
    assert storage.migrate_legacy_folder(tmp_path / "Fin Calc", current) is False
    assert not current.exists()


def test_failed_rename_keeps_the_legacy_folder(tmp_path, monkeypatch):
    legacy = tmp_path / "Fin Calc"
    legacy.mkdir()
    def locked(self, target):
        raise PermissionError("in use")
    monkeypatch.setattr(Path, "rename", locked)
    assert storage.migrate_legacy_folder(legacy, tmp_path / "fin-calc") is False
    assert legacy.is_dir()


def test_compiled_build_migrates_legacy_user_folder(tmp_path, monkeypatch):
    bundle = tmp_path / "unpacked"
    bundle.mkdir()
    local = tmp_path / "local"
    (local / "Fin Calc" / "data").mkdir(parents=True)
    (local / "Fin Calc" / "data" / "history.json").write_text("[]", encoding="utf-8")
    namespace = run_compiled_path_handler(bundle, tmp_path / "app", local, monkeypatch)
    assert namespace["ROOT_DIR"] == local / "fin-calc"
    assert (local / "fin-calc" / "data" / "history.json").read_text(encoding="utf-8") == "[]"
    assert not (local / "Fin Calc").exists()
