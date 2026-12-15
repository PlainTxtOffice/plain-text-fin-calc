"""Check how the feedback draft names the way the app was installed."""

import pytest

from plain_text_fin_calc.ui.gui import feedback


def test_summary_has_an_install_line() -> None:
    summary = feedback.with_install_line("App 1.2.3\nWindows 11\nAMD64", "Installer")
    assert summary.splitlines() == [
        "App 1.2.3",
        "Install: Installer",
        "Windows 11",
        "AMD64",
    ]


def test_running_from_source_is_named() -> None:
    assert feedback.install_kind() == "Source"


@pytest.mark.parametrize(
    ("packaged", "expected"),
    [
        (True, "Microsoft Store"),
        (False, "Installer"),
    ],
)
def test_compiled_builds_are_told_apart(
    monkeypatch: pytest.MonkeyPatch,
    packaged: bool,
    expected: str,
) -> None:
    monkeypatch.setitem(feedback.__dict__, "__compiled__", object())
    monkeypatch.setattr(feedback, "has_package_identity", lambda: packaged)
    assert feedback.install_kind() == expected
