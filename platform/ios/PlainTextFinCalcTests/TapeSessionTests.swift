import Foundation
import Testing
@testable import PlainTextFinCalc

@Test func sessionTapeRoundTrip() throws {
    let first = try #require(TapeSession(name: "Estimate"))
    let next = try #require(TapeSession(name: " Estimate "))
    #expect(TapeSession(name: "   ") == nil)
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let historyURL = folder.appendingPathComponent("history.json")
    let settingsURL = folder.appendingPathComponent("settings.json")
    let history = History(entries: [
        HistoryEntry(expression: "5", result: "5", timestamp: .now),
        HistoryEntry(expression: "2", result: "2", timestamp: .now, sessionID: first.id),
        HistoryEntry(expression: "3 + 4", result: "7", timestamp: .now,
                     rpnInput: "3 ENTER 4 +", sessionID: next.id),
    ])
    try HistoryStore.writeHistory(history, to: historyURL)
    try SettingsStore.writeSettings(Settings(activeSession: next), to: settingsURL)
    let loaded = HistoryStore.loadHistory(from: historyURL)
    let active = SettingsStore.loadSettings(from: settingsURL).activeSession
    #expect(active == next)
    #expect(loaded.entries.count == 3)
    #expect(HistoryExport.formatText(loaded, session: active) == "Estimate\n\n3 + 4 = 7\nRPN input: 3 ENTER 4 +\n")
}
