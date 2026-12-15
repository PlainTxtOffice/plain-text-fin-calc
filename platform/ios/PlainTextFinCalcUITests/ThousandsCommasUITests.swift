import XCTest

/// Looks at thousands commas on screen: a typed number, a result and its
/// history row, the press-and-hold menus (never with the on-screen
/// keyboard), hardware-keyboard typing after them, and the
/// Commas in numbers switch in Settings.
///
/// Skipped unless the test runner's environment sets `COMMAS_CHECK=1`
/// (run `xcodebuild` with `TEST_RUNNER_COMMAS_CHECK=1`) on a fresh install.
/// It leaves screenshot attachments named `commas-*` and clears its history
/// at the end.
@MainActor
final class ThousandsCommasUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        #if targetEnvironment(simulator)
        guard ProcessInfo.processInfo.environment["COMMAS_CHECK"] == "1" else {
            throw XCTSkip("Set TEST_RUNNER_COMMAS_CHECK=1 to check thousands commas.")
        }
        #else
        throw XCTSkip("The thousands commas check runs in the Simulator only.")
        #endif
    }

    func testCommasOnScreen() throws {
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 10))

        // A hardware keyboard types at launch, with no tap first.
        Thread.sleep(forTimeInterval: 1)
        for key in ["4", "3", "2", "1"] { app.typeKey(key, modifierFlags: []) }
        XCTAssertTrue(app.staticTexts["4,321"].waitForExistence(timeout: 5), "Typing at launch did not reach the calculator")
        expectNoKeyboard("after typing at launch")
        press("clear")

        press("1", "2", "3", "4", "5", "6", "7", "decimal point", "8", "9")
        XCTAssertTrue(app.staticTexts["1,234,567.89"].waitForExistence(timeout: 5))
        press("multiply", "1", "2")
        press("equals")
        XCTAssertTrue(app.staticTexts["14,814,814.68"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["1,234,567.89 \u{00D7} 12"].exists)
        capture("commas-display-and-history")

        // Press and hold the display: Copy puts the plain number,
        // 14814814.68, on the clipboard.
        app.descendants(matching: .any)["display"].firstMatch.press(forDuration: 1.2)
        let copy = app.buttons["Copy"].firstMatch
        XCTAssertTrue(copy.waitForExistence(timeout: 5))
        expectNoKeyboard("with the display menu open")
        capture("commas-copy-menu")
        copy.tap()
        expectNoKeyboard("after Copy")
        capture("commas-after-copy")
        // The test runner may not read the clipboard; the run script checks
        // it with simctl pbpaste after the test.

        // Press and hold a history row: its menu opens with no on-screen
        // keyboard. Close it without copying.
        let row = app.buttons.matching(NSPredicate(format: "label CONTAINS ' equals '")).firstMatch
        row.press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["Copy Result"].waitForExistence(timeout: 5))
        expectNoKeyboard("with the history menu open")
        capture("commas-history-menu")
        closeMenu()
        XCTAssertFalse(app.buttons["Copy Result"].exists, "The history menu did not close")
        expectNoKeyboard("after the history menu closed")

        app.buttons["settingsButton"].tap()
        let toggle = app.switches["thousandsCommasToggle"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "1")
        capture("commas-setting")

        // Off: the same numbers show plain at once.
        toggle.switches.firstMatch.tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(app.staticTexts["14814814.68"].waitForExistence(timeout: 5))
        capture("commas-off")

        app.buttons["settingsButton"].tap()
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        toggle.switches.firstMatch.tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(app.staticTexts["14,814,814.68"].waitForExistence(timeout: 5))

        // A hardware keyboard still types after the menus. XCUITest cannot
        // send Return or Delete to onKeyPress, so only digits are typed here.
        for key in ["1", "2", "3", "4"] { app.typeKey(key, modifierFlags: []) }
        if !app.staticTexts["1,234"].waitForExistence(timeout: 5) {
            capture("commas-typing-failed")
            XCTFail("Typed 1234 on a hardware keyboard did not show 1,234")
        }
        expectNoKeyboard("while typing on a hardware keyboard")

        app.buttons["History"].tap()
        app.buttons["Clear History"].firstMatch.tap()
        let buttons = app.buttons.matching(NSPredicate(format: "label == 'Clear'"))
        buttons.element(boundBy: buttons.count - 1).tap()
    }

    private func press(_ keys: String...) {
        for key in keys {
            app.buttons[key].firstMatch.tap()
        }
    }

    /// Fails if the on-screen keyboard is showing.
    private func expectNoKeyboard(_ when: String) {
        Thread.sleep(forTimeInterval: 0.8)
        XCTAssertEqual(app.keyboards.count, 0, "The on-screen keyboard showed \(when)")
    }

    /// Closes an open menu by tapping the dimmed area above it (a tap on the
    /// status bar does not count).
    private func closeMenu() {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.22)).tap()
        Thread.sleep(forTimeInterval: 0.8)
    }

    private func capture(_ name: String) {
        Thread.sleep(forTimeInterval: 0.5)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
