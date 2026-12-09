import XCTest

/// Captures the App Store screenshots in the Simulator.
///
/// Skipped unless the test runner's environment sets
/// `CAPTURE_STORE_SCREENSHOTS=1` (run `xcodebuild` with
/// `TEST_RUNNER_CAPTURE_STORE_SCREENSHOTS=1` in its environment), so ordinary
/// test runs stay fast. It enters sample calculations, so it stops before
/// changing anything if the tape already holds history. At the end it puts the
/// input mode and theme back and clears the sample history, so it can run
/// again. Each
/// screenshot is a test attachment named `NN-screen`; export them with
/// `xcrun xcresulttool export attachments`, or run
/// `scripts/capture-store-screenshots.sh`.
@MainActor
final class StoreScreenshotsUITests: XCTestCase {
    private static let rpnChoice = "RPN (reverse Polish notation)"
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        #if targetEnvironment(simulator)
        guard ProcessInfo.processInfo.environment["CAPTURE_STORE_SCREENSHOTS"] == "1" else {
            throw XCTSkip("Set TEST_RUNNER_CAPTURE_STORE_SCREENSHOTS=1 to capture store screenshots.")
        }
        #else
        throw XCTSkip("Store screenshots are captured in the Simulator only.")
        #endif
    }

    func testCaptureStoreScreenshots() throws {
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 10))
        XCTAssertTrue(
            app.staticTexts["Calculations appear here"].exists,
            "Run on a fresh install: the tape already holds history.",
        )

        enterSampleCalculations()
        reuseGrowthResult()
        settle()
        capture("01-calculator")

        // RPN mode: a calculation on the tape and two numbers on the stack.
        chooseInputMode(Self.rpnChoice)
        XCTAssertTrue(app.buttons["enter"].waitForExistence(timeout: 5), "No ENTER key in RPN mode")
        press(
            "4", "8", "2", "0", "decimal point", "1", "5", "enter",
            "1", "2", "4", "9", "decimal point", "9", "9", "minus",
        )
        press("2", "5", "0", "0", "enter", "1", "2")
        settle()
        capture("02-rpn-mode")
        press("clear")
        chooseInputMode("Algebraic")
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 5), "No = key in algebraic entry")
        reuseGrowthResult()

        // No History menu screenshot: opening it brings up the software
        // keyboard in the Simulator.
        openSettings()
        settle()
        capture("03-settings")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Save"].waitForNonExistence(timeout: 5))

        let theme = try chooseTheme("Light")
        settle()
        capture("04-light-theme")

        // Put things back so the next run starts the same way.
        _ = try chooseTheme(theme)
        press("clear")
        clearHistory()
    }

    // MARK: Steps

    /// Fills the tape with everyday and financial sums.
    private func enterSampleCalculations() {
        // Decimal arithmetic: 0.1 + 0.2 is exactly 0.3.
        press("0", "decimal point", "1", "plus", "0", "decimal point", "2", "equals")
        // Monthly budget: (3200 - 450) x 12.
        press(
            "open parenthesis", "3", "2", "0", "0", "minus", "4", "5", "0",
            "close parenthesis", "multiply", "1", "2", "equals",
        )
        // Sales tax: 249.95 x 1.0725.
        press(
            "2", "4", "9", "decimal point", "9", "5", "multiply", "1", "decimal point",
            "0", "7", "2", "5", "equals",
        )
        // Compound growth: 2500 x (1 + 0.045) ^ 10.
        press(
            "2", "5", "0", "0", "multiply", "open parenthesis", "1", "plus", "0",
            "decimal point", "0", "4", "5", "close parenthesis", "power", "1", "0",
            "equals",
        )
        // Base-10 logarithm: log(1000).
        press("log base 10", "open parenthesis", "1", "0", "0", "0", "close parenthesis", "equals")
    }

    /// Reuses the compound-growth result from the tape at full precision in
    /// an unfinished expression: the result divided by 12.
    private func reuseGrowthResult() {
        press("clear")
        let row = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH '2500 * ( 1 + 0.045 ) ^ 10 equals'"),
        ).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        press("divide", "1", "2")
    }

    private func openSettings() {
        openMenu("More", item: "Settings").tap()
        XCTAssertTrue(app.buttons["Save"].waitForExistence(timeout: 5))
    }

    /// Picks an input mode in Settings and saves.
    private func chooseInputMode(_ mode: String) {
        openSettings()
        let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Input mode'")).firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 5), "No Input mode setting")
        picker.tap()
        let choice = app.buttons[mode].firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 5), "No \(mode) choice")
        choice.tap()
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Save"].waitForNonExistence(timeout: 5))
    }

    /// Picks a theme in Settings and saves. Returns the theme selected before.
    private func chooseTheme(_ theme: String) throws -> String {
        openSettings()
        let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Theme'")).firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        let current = [picker.value as? String ?? "", picker.label]
            .map { $0.replacingOccurrences(of: "Theme, ", with: "") }
            .first { $0 == "Dark" || $0 == "Light" }
        let previous = try XCTUnwrap(current, "Current theme not readable")
        picker.tap()
        let choice = app.buttons[theme].firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 5))
        choice.tap()
        app.buttons["Save"].tap()
        XCTAssertTrue(app.buttons["Save"].waitForNonExistence(timeout: 5))
        return previous
    }

    private func clearHistory() {
        openMenu("History", item: "Clear History").tap()
        // The confirmation dialog repeats the button; the last one confirms.
        XCTAssertTrue(app.staticTexts["Clear All History?"].waitForExistence(timeout: 5))
        let buttons = app.buttons.matching(NSPredicate(format: "label == 'Clear History'"))
        buttons.element(boundBy: buttons.count - 1).tap()
        XCTAssertTrue(app.staticTexts["Calculations appear here"].waitForExistence(timeout: 5))
    }

    // MARK: Helpers

    private func press(_ keys: String...) {
        for key in keys {
            app.buttons[key].firstMatch.tap()
        }
    }

    /// Opens a toolbar menu and returns one of its items. A tap can land
    /// while the previous screen is still animating, so it tries twice.
    private func openMenu(_ menu: String, item: String) -> XCUIElement {
        let button = app.buttons[item].firstMatch
        for _ in 0..<2 {
            app.buttons[menu].tap()
            if button.waitForExistence(timeout: 3) { return button }
        }
        XCTFail("The \(menu) menu has no \(item) item")
        return button
    }

    /// Lets animations finish before a capture.
    private func settle() {
        Thread.sleep(forTimeInterval: 1.5)
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
