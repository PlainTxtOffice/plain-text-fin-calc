import Foundation
import Testing

@testable import PlainTextFinCalc

@Suite("Thousands commas")
@MainActor
struct ThousandsCommasTests {
    let folder = TemporaryFolder()

    @Test(arguments: [
        ("999", "999"),
        ("1000", "1,000"),
        ("-1234567.8901", "-1,234,567.8901"),
        ("1234.", "1,234."),
        ("0.12345", "0.12345"),
        ("1E+30", "1E+30"),
        ("1234567890123456789012345678", "1,234,567,890,123,456,789,012,345,678"),
        ("", ""),
        ("Error", "Error"),
    ])
    func groupsOneNumber(value: String, expected: String) {
        #expect(Formatting.groupThousands(value) == expected)
    }

    @Test func groupsEveryNumberInAnExpression() {
        #expect(
            Formatting.groupNumbers(in: "2500 * ( 1 + 0.045 ) ^ 10")
                == "2,500 * ( 1 + 0.045 ) ^ 10",
        )
        #expect(Formatting.groupNumbers(in: "log ( 1000 )") == "log ( 1,000 )")
        #expect(Formatting.groupNumbers(in: "-12345 - 6789.125") == "-12,345 - 6,789.125")
        #expect(Formatting.groupNumbers(in: "1E+30 + 4000") == "1E+30 + 4,000")
    }

    private func makeSession(settings: Settings = Settings()) -> CalculatorSession {
        CalculatorSession(
            history: History(),
            settings: settings,
            historyURL: folder.file("history.json"),
            settingsURL: folder.file("settings.json"),
        )
    }

    private func type(_ session: CalculatorSession, _ keys: String) {
        for key in keys {
            session.addSymbol(String(key))
        }
    }

    @Test func typingGroupsDigitByDigit() {
        let session = makeSession()
        var shown: [String] = []
        for key in "1234567.5" {
            session.addSymbol(String(key))
            shown.append(session.shownDisplayText)
        }
        #expect(shown == [
            "1", "12", "123", "1,234", "12,345", "123,456", "1,234,567",
            "1,234,567.", "1,234,567.5",
        ])
        // The stored input stays plain.
        #expect(session.inputTokens == ["1234567.5"])
    }

    @Test func backspaceRemovesADigitNotAComma() {
        let session = makeSession()
        type(session, "1234")
        #expect(session.shownDisplayText == "1,234")
        session.backspace()
        #expect(session.shownDisplayText == "123")
        #expect(session.displayText == "123")
    }

    @Test func resultsAndHistoryGroupButStayPlainUnderneath() throws {
        let session = makeSession()
        type(session, "1234567*2")
        session.evaluate()
        #expect(session.displayText == "2469134")
        #expect(session.shownDisplayText == "2,469,134")
        let entry = try #require(session.history.entries.last)
        #expect(entry.result == "2469134")
        #expect(entry.expression == "1234567 * 2")
        #expect(session.showNumbers(entry.expression) == "1,234,567 * 2")
        #expect(session.showResult(entry.result) == "2,469,134")
    }

    @Test func decimalPlacesRoundBeforeGrouping() {
        let session = makeSession(settings: Settings(decimalPlaces: 2))
        #expect(session.showResult("1234567.891") == "1,234,567.89")
    }

    @Test func rpnRegistersGroup() {
        let session = makeSession(settings: Settings(inputMode: .rpn))
        type(session, "12345")
        session.enter()
        type(session, "1000")
        #expect(session.shownDisplayText == "1,000")
        #expect(session.shownYText == "12,345")
        #expect(session.rpnYText == "12345")
    }

    @Test func turningTheSettingOffShowsPlainNumbers() {
        let session = makeSession()
        type(session, "12345")
        #expect(session.shownDisplayText == "12,345")
        var settings = session.settings
        settings.thousandsCommas = false
        session.applySettings(settings)
        #expect(session.shownDisplayText == "12345")
        #expect(session.showResult("98765") == "98765")
        settings.thousandsCommas = true
        session.applySettings(settings)
        #expect(session.shownDisplayText == "12,345")
    }

    @Test func settingIsOnByDefault() {
        #expect(Settings().thousandsCommas)
    }

    @Test func settingRoundTripsAndOldFilesReadAsOn() throws {
        let url = folder.file("settings.json")
        try SettingsStore.writeSettings(Settings(thousandsCommas: false), to: url)
        #expect(SettingsStore.loadSettings(from: url).thousandsCommas == false)
        let text = try String(contentsOf: url, encoding: .utf8)
        #expect(text.contains("\"thousands_commas\" : false"))

        try folder.write(
            "{\"decimal_places\": 2, \"theme\": \"dark\", \"input_mode\": \"algebraic\"}",
            to: "old.json",
        )
        let old = SettingsStore.loadSettings(from: folder.file("old.json"))
        #expect(old.thousandsCommas)
        #expect(old.decimalPlaces == 2)
    }

    @Test func displayCopyTextIsPlain() {
        let session = makeSession()
        type(session, "1234567.5")
        #expect(session.shownDisplayText == "1,234,567.5")
        #expect(DisplayView.copyText(plain: session.displayText) == "1234567.5")
        session.evaluate()
        #expect(DisplayView.copyText(plain: session.displayText) == "1234567.5")
        #expect(DisplayView.copyText(plain: "") == "0")
    }

    @Test func exportsStayPlain() {
        let session = makeSession()
        type(session, "1234567+1")
        session.evaluate()
        let csv = HistoryExport.formatCSV(session.history)
        let text = HistoryExport.formatText(session.history, session: nil)
        for export in [csv, text] {
            #expect(export.contains("1234568"))
            #expect(!export.contains("1,234,568"))
        }
    }
}
