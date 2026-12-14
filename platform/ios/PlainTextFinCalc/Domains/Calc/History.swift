import Foundation

/// Identifies a fresh tape even when two sessions use the same name.
struct TapeSession: Codable, Equatable, Sendable {
    let id: UUID
    let name: String

    init?(name: String) {
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, !title.contains(where: \.isNewline) else { return nil }
        self.id = UUID()
        self.name = title
    }
}

/// A single calculation record.
struct HistoryEntry: Equatable, Sendable {
    /// The expression as entered (e.g. "12 + 3").
    var expression: String
    /// The full-precision Decimal result as a string (e.g. "15").
    var result: String
    /// When the calculation was performed.
    var timestamp: Date
    /// The RPN keystrokes that produced the entry (e.g. "12 ENTER 3 +");
    /// nil for an entry made in algebraic mode.
    var rpnInput: String? = nil
    var sessionID: UUID? = nil
}

/// In-memory ordered list of calculation history entries.
struct History: Equatable, Sendable {
    static let defaultCap = 1000
    static let minCap = 1
    static let maxCap = 10_000

    /// The cap Settings saves: nil when unlimited, otherwise the requested
    /// number kept within `minCap` and `maxCap`.
    static func cap(requested: Int, unlimited: Bool) -> Int? {
        unlimited ? nil : min(max(requested, minCap), maxCap)
    }

    var entries: [HistoryEntry] = []
    /// Maximum retained entries; nil means unlimited.
    private(set) var maxEntries: Int?

    init(entries: [HistoryEntry] = [], maxEntries: Int? = nil) {
        self.entries = entries
        self.maxEntries = maxEntries
    }

    func entries(for session: TapeSession?) -> [HistoryEntry] {
        guard let session else { return entries }
        return entries.filter { $0.sessionID == session.id }
    }

    /// Add a new entry, trimming the oldest if over the cap.
    mutating func append(_ entry: HistoryEntry) {
        entries.append(entry)
        trim(to: maxEntries)
    }

    /// Set a new cap and drop the oldest entries beyond it.
    ///
    /// A cap of 0 empties the history.
    mutating func trim(to maxEntries: Int?) {
        self.maxEntries = maxEntries
        if let maxEntries, entries.count > maxEntries {
            entries.removeFirst(entries.count - maxEntries)
        }
    }

    /// Remove all entries from the history.
    mutating func clearAll() {
        entries.removeAll()
    }
}
