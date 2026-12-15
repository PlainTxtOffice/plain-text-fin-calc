"""Exercise distribution privacy and release validation contracts."""

import importlib.util
import shutil
import subprocess
from pathlib import Path

import pytest

PROJECT = Path(__file__).resolve().parents[2]
MODULE = PROJECT / "scripts" / "nuitka" / "BuildSupport.psm1"
POWERSHELL = shutil.which("pwsh")


def helper(name):
    spec = importlib.util.spec_from_file_location(name, PROJECT / "scripts" / "nuitka" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_privacy_scan_handles_chunk_boundary_and_utf16(tmp_path, monkeypatch):
    monkeypatch.setenv("USERNAME", "private-test-user")
    project = tmp_path / "project"
    project.mkdir()
    (project / "pyproject.toml").write_text('[project]\nauthors = [{email = "private@example.test"}]', encoding="utf-8")
    dist = tmp_path / "main.dist"
    dist.mkdir()
    (dist / "app.exe").write_bytes(b"x" * (1024 * 1024 - 4) + b"private-test-user")
    (dist / "settings.txt").write_bytes("private@example.test".encode("utf-16le"))
    hits = helper("privacy_scan").scan(dist, project, tmp_path)
    assert {hit["term"] for hit in hits} == {"private-test-user", "private@example.test"}


def test_release_validator_reports_without_mutation(tmp_path):
    dist = tmp_path / "main.dist"
    dist.mkdir()
    exe = dist / "PlainTextFinCalc.exe"
    exe.write_bytes(b"executable fixture")
    validator = helper("validate_dist")
    assert validator.validate(dist, PROJECT) == []
    saved = dist / "data" / "history.json"
    saved.parent.mkdir()
    saved.write_text("[]", encoding="utf-8")
    problems = validator.validate(dist, PROJECT)
    assert any("history.json" in problem for problem in problems)
    assert saved.read_text(encoding="utf-8") == "[]"
    assert exe.read_bytes() == b"executable fixture"


def test_release_validator_rejects_missing_outputs(tmp_path):
    validator = helper("validate_dist")
    assert validator.validate(tmp_path / "absent", PROJECT)
    assert validator.validate(tmp_path, PROJECT) == ["Distribution contains no executable."]


def test_release_validator_rejects_developer_tools(tmp_path):
    dist = tmp_path / "main.dist"
    dist.mkdir()
    (dist / "PlainTextFinCalc.exe").write_bytes(b"executable fixture")
    # Typer needs pydantic at runtime, so its packages are allowed.
    (dist / "pydantic").mkdir()
    (dist / "pydantic_core").mkdir()
    validator = helper("validate_dist")
    assert validator.validate(dist, PROJECT) == []
    (dist / "mypy").mkdir()
    (dist / "ast_serialize").mkdir()
    (dist / "librt.cp314-win_amd64.pyd").write_bytes(b"extension fixture")
    assert validator.validate(dist, PROJECT) == [
        "Developer tool in the build: ast_serialize",
        "Developer tool in the build: librt.cp314-win_amd64.pyd",
        "Developer tool in the build: mypy",
    ]


@pytest.mark.skipif(not POWERSHELL, reason="PowerShell 7 is required")
def test_nuitka_arguments_leave_out_pydantic_mypy_plugins(tmp_path):
    script = tmp_path / "arguments.ps1"
    script.write_text(
        "param($Module)\n"
        "$ErrorActionPreference = 'Stop'\n"
        "Import-Module $Module -Force\n"
        "$config = [pscustomobject]@{Filename='PlainTextFinCalc.exe';Output='out';Icon='icon.ico';"
        "Title='PlainTextFinCalc';Version='0.1.1';Description='d';Company='c';Copyright='c'}\n"
        "Get-NuitkaArguments $config 'disable'\n",
        encoding="utf-8",
    )
    result = subprocess.run(
        [str(POWERSHELL), "-NoProfile", "-NonInteractive", "-File", str(script), str(MODULE)],
        capture_output=True, text=True, check=True, timeout=30,
    )
    arguments = result.stdout.splitlines()
    assert "--nofollow-import-to=pydantic.mypy" in arguments
    assert "--nofollow-import-to=pydantic.v1.mypy" in arguments
    # pydantic itself must still be followed, because Typer loads it.
    assert not [argument for argument in arguments if argument.endswith(("=pydantic", "=pydantic_core"))]