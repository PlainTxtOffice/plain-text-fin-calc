"""History model for the calculator domain."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import TYPE_CHECKING
from uuid import uuid4

if TYPE_CHECKING:
    from datetime import datetime

DEFAULT_HISTORY_CAP = 1000
MIN_HISTORY_CAP = 1
MAX_HISTORY_CAP = 10_000


@dataclass(frozen=True)
class TapeSession:
    """Identify one named tape independently of its display name."""

    id: str
    name: str

    @classmethod
    def start(cls, name: str) -> TapeSession:
        """Start a distinct tape with a single-line heading."""
        title = name.strip()
        if not title or len(title.splitlines()) != 1:
            msg = "Enter a single-line session name."
            raise ValueError(msg)
        return cls(str(uuid4()), title)


@dataclass
class HistoryEntry:
    """A single calculation record.

    Parameters
    ----------
    expression : str
        The expression as entered (e.g. "12 + 3").
    result : str
        The Decimal result as a string (e.g. "15").
    timestamp : datetime
        When the calculation was performed.
    rpn_input : str | None
        The keys that produced an RPN calculation (e.g. "3 ENTER 4 +").
        An entry is an RPN entry exactly when this is a non-empty string;
        algebraic entries have None.

    """

    expression: str
    result: str
    timestamp: datetime
    rpn_input: str | None = None
    session_id: str | None = None


@dataclass
class History:
    """In-memory ordered list of calculation history entries.

    Parameters
    ----------
    entries : list[HistoryEntry]
        Pre-existing entries to initialize with.
    max_entries : int | None
        Maximum retained entries; None means unlimited.

    """

    entries: list[HistoryEntry] = field(default_factory=list)
    max_entries: int | None = None

    def tape_entries(self, session: TapeSession | None) -> list[HistoryEntry]:
        """Return the active tape, or the full history outside a session."""
        if session is None:
            return self.entries
        return [
            entry for entry in self.entries if entry.session_id == session.id
        ]

    def append(self, entry: HistoryEntry) -> None:
        """Add a new entry, trimming the oldest if over the cap.

        A cap of 0 means no entries are retained.
        """
        self.entries.append(entry)
        self.trim_to(self.max_entries)

    def trim_to(self, max_entries: int | None) -> None:
        """Set a new cap and drop the oldest entries beyond it.

        A cap of 0 empties the history.
        """
        self.max_entries = max_entries
        if max_entries is not None and len(self.entries) > max_entries:
            del self.entries[: len(self.entries) - max_entries]

    def clear_all(self) -> None:
        """Remove all entries from the history."""
        self.entries.clear()
