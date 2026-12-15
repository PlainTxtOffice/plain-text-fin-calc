"""Remove the app's own data when the uninstaller asks.

The installer's uninstall dialog has two boxes, both off by default:
"Also remove my settings and history" and "Also remove my exported files".
For each ticked box, the uninstaller runs the installed app once with
``--remove-user-data`` and the part to remove, before it deletes the app's
files. The uninstaller never does this on an upgrade or a repair, and a
silent uninstall ticks no boxes.

- Only the app's known items inside its data folder are removed: the history
  and settings files, the app's log files, and the exports folder.
- The data folder itself goes only when it ends up empty.
- Links and anything outside the data folder are never followed or removed.
- Removal runs only for an installed copy, never from source, where the
  data folder is the project folder.
"""

from __future__ import annotations

import re
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from collections.abc import Sequence
    from pathlib import Path

REMOVE_FLAG = "--remove-user-data"
SETTINGS_AND_HISTORY = "settings-and-history"
EXPORTS = "exports"
PARTS = (SETTINGS_AND_HISTORY, EXPORTS)

# The app's files in data\ and the log names its rotating handlers use:
# fin-calc.log, fin-calc.1.log, and the default fin-calc.log.1 form.
_DATA_FILES = ("history.json", "settings.json")
_LOG_STEMS = {"logs": "fin-calc", "logs/api": "http"}

# Exit statuses for the uninstaller's log; the uninstaller ignores them.
EXIT_DONE = 0
EXIT_NOT_INSTALLED = 1
EXIT_USAGE = 2


def _is_link(path: Path) -> bool:
    """Return whether a path is a symbolic link or a Windows junction."""
    return path.is_symlink() or path.is_junction()


def _delete_file(path: Path) -> bool:
    """Delete one regular file; leave links, folders, and locked files."""
    if _is_link(path) or not path.is_file():
        return False
    try:
        path.unlink()
    except OSError:
        return False
    return True


def _remove_empty_folder(path: Path) -> bool:
    """Remove a folder only when it is empty and not a link."""
    if _is_link(path) or not path.is_dir():
        return False
    try:
        path.rmdir()
    except OSError:
        return False
    return True


def _log_files(folder: Path, stem: str) -> list[Path]:
    """Return the app's log files in a folder, current and rotated."""
    if _is_link(folder) or not folder.is_dir():
        return []
    pattern = re.compile(rf"{re.escape(stem)}(\.\d+)?\.log(\.\d+)?")
    return [
        entry
        for entry in folder.iterdir()
        if pattern.fullmatch(entry.name) is not None
    ]


def remove_settings_and_history(root: Path) -> list[Path]:
    """Remove the history, settings, and log files, then their empty folders.

    Returns the files and folders removed.
    """
    removed: list[Path] = []
    data = root / "data"
    if not _is_link(data):
        removed += [
            path for path in (data / name for name in _DATA_FILES)
            if _delete_file(path)
        ]
    for folder_name, stem in _LOG_STEMS.items():
        removed += [
            path for path in _log_files(root / folder_name, stem)
            if _delete_file(path)
        ]
    # Deepest first, so a parent can go once its children have.
    for folder in (data / "cache", data, root / "logs" / "api", root / "logs"):
        if _remove_empty_folder(folder):
            removed.append(folder)
    return removed


def remove_exports(root: Path) -> list[Path]:
    """Remove the exports folder's files and folders, never following links.

    A file that cannot be deleted, and the folders that hold it, are left.
    Returns the files and folders removed.
    """
    exports = root / "exports"
    if _is_link(exports) or not exports.is_dir():
        return []
    return _empty_folder_tree(exports)


def _empty_folder_tree(folder: Path) -> list[Path]:
    """Delete a folder's files and subfolders, then the folder if empty.

    os.walk would descend into a Windows junction, so this walks by hand
    and leaves every link, and what it points to, in place.
    """
    removed: list[Path] = []
    try:
        entries = list(folder.iterdir())
    except OSError:
        return removed
    for entry in entries:
        if _is_link(entry):
            continue
        if entry.is_dir():
            removed += _empty_folder_tree(entry)
        elif _delete_file(entry):
            removed.append(entry)
    if _remove_empty_folder(folder):
        removed.append(folder)
    return removed


def remove_user_data(
    root: Path,
    *,
    settings_and_history: bool,
    exports: bool,
) -> list[Path]:
    """Remove the chosen parts, then the data folder if it is left empty."""
    removed: list[Path] = []
    if settings_and_history:
        removed += remove_settings_and_history(root)
    if exports:
        removed += remove_exports(root)
    if (settings_and_history or exports) and _remove_empty_folder(root):
        removed.append(root)
    return removed


def run_from_uninstaller(
    parts: Sequence[str],
    root: Path,
    *,
    installed: bool,
) -> int:
    """Remove the parts the uninstaller names, such as ``exports``.

    Unknown or missing parts remove nothing, and a copy run from source
    removes nothing, because its data folder is the project folder.
    """
    if not parts or any(part not in PARTS for part in parts):
        return EXIT_USAGE
    if not installed:
        return EXIT_NOT_INSTALLED
    remove_user_data(
        root,
        settings_and_history=SETTINGS_AND_HISTORY in parts,
        exports=EXPORTS in parts,
    )
    return EXIT_DONE
