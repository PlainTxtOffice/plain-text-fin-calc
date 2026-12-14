"""Select storage for development and installed runs."""

from __future__ import annotations

from typing import TYPE_CHECKING, Literal

if TYPE_CHECKING:
    from pathlib import Path

StorageMode = Literal["development", "installed"]


def select_storage(
    *,
    compiled: bool,
    development_root: Path,
    user_data_dir: Path,
) -> tuple[Path, StorageMode]:
    """Select the project folder from source, else the per-user folder.

    - Creates nothing; the app makes its folders when it first writes.
    - Never moves or deletes existing application data.
    """
    if not compiled:
        return development_root, "development"
    return user_data_dir, "installed"


def migrate_legacy_folder(legacy: Path, current: Path) -> bool:
    """Rename a data folder left under an earlier name to the current name.

    - Moves only when the legacy folder exists and the current one does not,
      so it never merges or overwrites data.
    - Leaves the legacy folder in place when the rename fails, and the app
      then starts with a new folder.
    """
    if current.exists() or not legacy.is_dir():
        return False
    try:
        legacy.rename(current)
    except OSError:
        return False
    return True
