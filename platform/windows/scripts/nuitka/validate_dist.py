"""Inspect installer inputs without changing the distribution."""

import json
import sys
from pathlib import Path

# Developer tools that must never ship. Nuitka's pydantic rules pull in mypy
# through pydantic's mypy plug-in unless the build leaves that plug-in out.
DEVELOPER_TOOLS = frozenset({"mypy", "librt", "ast_serialize"})


def developer_tools(dist: Path) -> list[str]:
    """List the top-level packages or extension modules of developer tools.

    Args:
        dist: The distribution folder to inspect.

    Returns:
        One problem message for each developer tool found, sorted by name.

    """
    return [
        f"Developer tool in the build: {path.name}"
        for path in sorted(dist.iterdir())
        if path.name.split(".", 1)[0].casefold() in DEVELOPER_TOOLS
    ]


def validate(dist: Path, project: Path) -> list[str]:
    """Reject runtime data and private inputs using application paths."""
    sys.path.insert(0, str(project))
    from plain_text_fin_calc.config import path_handler as paths  # noqa: PLC0415

    if not dist.is_dir():
        return [f"Distribution folder does not exist: {dist}"]
    problems = []
    forbidden: set[str] = set()
    for name in (
        "DATA_DIR",
        "LOGS_DIR",
        "EXPORTS_DIR",
        "CACHE_DIR",
        "BACKUPS_DIR",
        "HISTORY_FILE",
        "SETTINGS_FILE",
    ):
        forbidden.add(getattr(paths, name).name.casefold())
    problems = [
        f"Runtime data or private input: {path.relative_to(dist)}"
        for path in dist.rglob("*")
        if path.name.casefold() in forbidden
        or path.name.casefold().endswith(".env")
    ]
    problems.extend(developer_tools(dist))
    if not any(dist.glob("*.exe")):
        problems.append("Distribution contains no executable.")
    return problems


if __name__ == "__main__":
    sys.stdout.write(json.dumps(validate(Path(sys.argv[1]), Path(sys.argv[2]))))
