import XCTest

/// Checks RPN (reverse Polish notation) input mode end to end in the
/// Simulator: the Settings picker, the ENTER, swap and drop keys, and the
/// tape rows RPN calculations leave.
///
/// Skipped unless the test runner's environment sets `RPN_CHECK=1` (run
/// `xcodebuild` with `TEST_RUNNER_RPN_CHECK=1` in its environment), so the
/// App Review walkthrough and the store screenshots run without it. It adds
/// calculations, so it stops before changing anything if the tape already
/// holds history. At the end it switches back to algebraic entry and clears
/// its own history, so it can run again. Each screenshot is a test attachment
/// named `NN-screen`.
@MainActor
final class RpnModeUITests: XCTestCase {
    private static let rpnChoice = "RPN (reverse Polish notation)"
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        #if targetEnvironment(simulator)
        guard ProcessInfo.processInfo.environment["RPN_CHECK"] == "1" else {
            throw XCTSkip("Set TEST_RUNNER_RPN_CHECK=1 to run the RPN mode check.")
        }
        #else
        throw XCTSkip("The RPN mode check runs in the Simulator only.")
        #endif
    }

    func testRpnCalculations() throws {
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 10))
        XCTAssertTrue(
            app.staticTexts["Results appear here. Tap one to reuse it."].exists,
            "Run on a fresh install: the tape already holds history.",
        )

        chooseInputMode(Self.rpnChoice)
        XCTAssertTrue(app.buttons["enter"].waitForExistence(timeout: 5), "No ENTER key in RPN mode")
        XCTAssertTrue(app.buttons["swap x and y"].exists, "No swap key in RPN mode")
        XCTAssertTrue(app.buttons["drop"].exists, "No DROP key in RPN mode")
        XCTAssertFalse(app.buttons["equals"].exists, "The = key stays in RPN mode")
        settle()
        capture("01-rpn-keypad")

        // y op x: 8 ENTER 2 / gives 4.
        press("8", "enter", "2", "divide")
        expectNewestTapeRow("8 / 2 equals 4")

        // The stack keeps 4 in Y while 3 and 4 are added.
        press("3", "enter", "4", "plus")
        expectNewestTapeRow("3 + 4 equals 7")

        // A typed number lifts the stack: 7 x 5, with 4 still below.
        press("5", "multiply")
        expectNewestTapeRow("7 * 5 equals 35")

        // Swap puts 4 in X and 35 in Y, so minus gives 35 - 4.
        press("swap x and y", "minus")
        expectNewestTapeRow("35 - 4 equals 31")

        // Change sign negates X; log takes one number.
        press("change sign", "1", "0", "0", "0", "log base 10")
        expectNewestTapeRow("log ( 1000 ) equals 3")
        settle()
        capture("02-rpn-tape")

        // DROP removes X, so plus then has one number too few and adds no row.
        press("drop", "plus")
        expectNewestTapeRow("log ( 1000 ) equals 3")
        settle()
        capture("03-rpn-too-few-operands")

        // Put things back so the next run starts the same way.
        press("clear")
        chooseInputMode("Algebraic")
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 5), "No = key in algebraic entry")
        clearHistory()
    }

    // MARK: Steps

    private func openSettings() {
        app.buttons["settingsButton"].tap()
        XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 5))
    }

    /// Picks an input mode in Settings, which applies it, then closes Settings.
    private func chooseInputMode(_ mode: String) {
        openSettings()
        let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Input mode'")).firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 5), "No Input mode setting")
        picker.tap()
        let choice = app.buttons[mode].firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 5), "No \(mode) choice")
        choice.tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["Done"].waitForNonExistence(timeout: 5))
    }

    private func clearHistory() {
        openMenu("History", item: "Clear History").tap()
        // The confirmation dialog's Clear button is the last one with that label.
        XCTAssertTrue(app.staticTexts["Clear History?"].waitForExistence(timeout: 5))
        let buttons = app.buttons.matching(NSPredicate(format: "label == 'Clear'"))
        buttons.element(boundBy: buttons.count - 1).tap()
        XCTAssertTrue(app.staticTexts["Results appear here. Tap one to reuse it."].waitForExistence(timeout: 5))
    }

    // MARK: Helpers

    private func press(_ keys: String...) {
        for key in keys {
            app.buttons[key].firstMatch.tap()
        }
    }

    /// Waits until the bottom tape row, which is always the newest entry,
    /// starts with `prefix`, so an older row cannot pass.
    private func expectNewestTapeRow(_ prefix: String) {
        let rows = app.buttons.matching(NSPredicate(format: "label CONTAINS ' equals '"))
        let deadline = Date().addingTimeInterval(5)
        var newestLabel = "no tape row"
        repeat {
            let newest = rows.allElementsBoundByIndex
                .filter(\.isHittable)
                .max { $0.frame.maxY < $1.frame.maxY }
            if let newest {
                newestLabel = newest.label
                if newestLabel.hasPrefix(prefix) { return }
            }
            Thread.sleep(forTimeInterval: 0.25)
        } while Date() < deadline
        XCTFail("The newest tape row is \(newestLabel), not \(prefix)")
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
