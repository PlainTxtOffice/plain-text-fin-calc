import XCTest

/// Walks through the typical user flow at a pace a viewer can follow, for the
/// screen recording App Review asks new apps for.
///
/// `testSimulatorWalkthrough` is the one `scripts/record-review-video.sh`
/// records in the Simulator, on a fresh install; it is skipped unless the test
/// runner's environment sets `RECORD_REVIEW_VIDEO=1` (the script runs
/// `xcodebuild` with `TEST_RUNNER_RECORD_REVIEW_VIDEO=1`). It starts and ends
/// a named session and switches to RPN mode and back, so it stops before
/// changing anything if the tape already holds history.
///
/// `testTypicalUserFlow` is for a recording on a device, made only when the
/// owner asks for one. Run it with the **PlainTextFinCalc Walkthrough** scheme, which
/// builds in Release and sets `FINCALC_WALKTHROUGH`; other schemes skip it.
/// Its rules: it only adds its own six calculations to the tape, the ones
/// checked with `expectNewestTapeRow`. It never taps Clear History, and it
/// opens Settings only to look, leaving with Cancel, so no setting changes.
/// Adding to a capped history would trim the user's oldest saved
/// calculations, so it stops before calculating anything unless
/// Settings > History > Unlimited is on. Existing tape entries on the device
/// stay and appear in the recording, so check the video before sharing it.
@MainActor
final class AppReviewWalkthroughUITests: XCTestCase {
    private static let rpnChoice = "RPN (reverse Polish notation)"
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// The whole flow in the Simulator. The app has no purchases.
    func testSimulatorWalkthrough() throws {
        #if targetEnvironment(simulator)
        guard ProcessInfo.processInfo.environment["RECORD_REVIEW_VIDEO"] == "1" else {
            throw XCTSkip("Run scripts/record-review-video.sh to record the review video.")
        }
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 10))
        XCTAssertTrue(
            app.staticTexts["Results appear here. Tap one to reuse it."].exists,
            "Run on a fresh install: the tape already holds history.",
        )
        pause(3)

        showCalculations()
        showHistoryMenu()
        showNamedSession()
        showSettings()
        showRPNMode()
        showFeedbackChoices()
        pause(3)
        #else
        throw XCTSkip("The Simulator walkthrough runs in the Simulator only.")
        #endif
    }

    /// The flow on a device. The app has no purchases, so the free flow is
    /// the whole flow.
    func testTypicalUserFlow() throws {
        try XCTSkipUnless(
            ProcessInfo.processInfo.environment["FINCALC_WALKTHROUGH"] != nil,
            "Run with the PlainTextFinCalc Walkthrough scheme to record the App Review video.",
        )
        app.launch()
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 10))
        try requireUnlimitedHistory()
        pause(3)

        showCalculations()
        showHistoryMenu()
        showSettings()
        showFeedbackChoices()
        pause(3)
    }

    // MARK: Steps

    /// Six calculations in algebraic entry, one of them reusing a tape row.
    private func showCalculations() {
        // Exact decimal arithmetic: 0.1 + 0.2 is exactly 0.3.
        calculate(["0.1", "plus", "0.2"])
        expectNewestTapeRow("0.1 + 0.2 equals 0.3")

        // Sales tax, then reuse that result at full precision from the tape.
        calculate(["1249.99", "multiply", "0.0825"])
        let tax = expectNewestTapeRow("1249.99 * 0.0825 equals 103.124175")
        press("clear")
        enter("1249.99")
        press("plus")
        tax.tap()
        pause(2)
        press("equals")
        pause(2)
        expectNewestTapeRow("1249.99 + 103.124175 equals 1353.114175")

        // Parentheses and powers: compound growth over ten years.
        calculate(["2500", "multiply", "open parenthesis", "1", "plus", "0.045", "close parenthesis", "power", "10"])
        expectNewestTapeRow("2500 * ( 1 + 0.045 ) ^ 10 equals 3882.42")

        // Base-10 logarithm and a result to 28 significant digits.
        calculate(["log base 10", "open parenthesis", "1000", "close parenthesis"])
        expectNewestTapeRow("log ( 1000 ) equals 3")
        calculate(["1", "divide", "3"])
        expectNewestTapeRow("1 / 3 equals 0.3333333333")
    }

    /// Starts a named session from the History menu, adds one calculation to
    /// it, and ends it again. The tape shows only the session's entries while
    /// the session is active.
    private func showNamedSession() {
        app.buttons["History"].tap()
        let start = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Start Session'")).firstMatch
        XCTAssertTrue(start.waitForExistence(timeout: 5), "No Start Session in the History menu")
        pause(1)
        start.tap()
        let field = app.textFields["Session name"]
        XCTAssertTrue(field.waitForExistence(timeout: 5), "No session name field")
        field.typeText("Books Reconciliation")
        pause(2)
        app.alerts.buttons["Start Session"].tap()
        XCTAssertTrue(app.staticTexts["Books Reconciliation"].waitForExistence(timeout: 5), "No session title")
        pause(2)
        calculate(["1800", "plus", "245.5"])
        expectNewestTapeRow("1800 + 245.5 equals 2045.5")
        pause(2)

        app.buttons["History"].tap()
        let end = app.buttons["End Session"]
        XCTAssertTrue(end.waitForExistence(timeout: 5), "No End Session in the History menu")
        pause(2)
        end.tap()
        XCTAssertTrue(app.staticTexts["Books Reconciliation"].waitForNonExistence(timeout: 5))
        pause(2)
    }

    /// Switches to RPN mode in Settings, calculates with ENTER, swap and
    /// drop, and switches back to algebraic entry.
    private func showRPNMode() {
        chooseInputMode(Self.rpnChoice)
        XCTAssertTrue(app.buttons["enter"].waitForExistence(timeout: 5), "No ENTER key in RPN mode")
        pause(3)

        // y op x: 120 ENTER 4 / gives 30.
        enter("120")
        press("enter")
        enter("4")
        press("divide")
        pause(2)
        expectNewestTapeRow("120 / 4 equals 30")

        // The result stays on the stack: 4820.15 ENTER 1249.99 -, then x 2.
        enter("4820.15")
        press("enter")
        enter("1249.99")
        press("minus")
        pause(2)
        expectNewestTapeRow("4820.15 - 1249.99 equals 3570.16")
        enter("2")
        press("multiply")
        pause(2)
        expectNewestTapeRow("3570.16 * 2 equals 7140.32")

        press("swap x and y")
        pause(2)
        press("drop")
        pause(2)
        press("clear")
        chooseInputMode("Algebraic")
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 5), "No = key in algebraic entry")
        pause(2)
    }

    /// Picks an input mode in Settings, which applies it, then closes Settings, at a pace a viewer can follow.
    private func chooseInputMode(_ mode: String) {
        openSettingsScreen()
        let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Input mode'")).firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 5), "No Input mode setting")
        pause(2)
        picker.tap()
        let choice = app.buttons[mode].firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 5), "No \(mode) choice")
        pause(2)
        choice.tap()
        pause(2)
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["Done"].waitForNonExistence(timeout: 5))
        pause()
    }

    /// Clears the input, enters `parts` (numbers are typed key by key, other
    /// entries are key labels), then presses equals.
    private func calculate(_ parts: [String]) {
        press("clear")
        for part in parts {
            if part.first?.isNumber == true {
                enter(part)
            } else {
                press(part)
            }
        }
        press("equals")
        pause(2)
    }

    /// Shows the History menu (Start Session, Export Text, Export CSV, Clear
    /// History) and closes it without choosing. The exports are not opened
    /// because a device's share sheet suggests the owner's contacts, which
    /// must not be recorded.
    private func showHistoryMenu() {
        app.buttons["History"].tap()
        XCTAssertTrue(app.buttons["Export CSV"].waitForExistence(timeout: 5), "No Export CSV in the History menu")
        XCTAssertTrue(app.buttons["Clear History"].exists, "No Clear History in the History menu")
        pause(3)
        tapOutside()
        pause()
    }

    /// Opens Settings, scrolls through it, and closes it without changing
    /// anything.
    private func showSettings() {
        openSettingsScreen()
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5), "Settings did not open")
        pause(3)
        app.swipeUp()
        pause(3)
        done.tap()
        pause()
    }

    /// Shows the Send Feedback screen (Report a Bug, Request a Feature, Use
    /// the Web Form) from its row in Settings, the only way in besides About,
    /// and leaves without choosing, so no mail draft or browser opens.
    private func showFeedbackChoices() {
        openSettingsScreen()
        XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 5), "Settings did not open")
        // The row is near the end of the list, which builds rows only as
        // they scroll into view.
        let row = app.buttons["Send Feedback"]
        var swipes = 0
        while !(row.exists && row.isHittable), swipes < 5 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(row.isHittable, "No Send Feedback row in Settings")
        pause(2)
        row.tap()
        XCTAssertTrue(app.buttons["Report a Bug"].waitForExistence(timeout: 5), "No feedback screen")
        pause(3)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 5), "Did not return to Settings")
        pause()
        app.buttons["Done"].tap()
        pause()
    }

    private func openSettingsScreen() {
        app.buttons["settingsButton"].tap()
        pause(1)
    }

    /// Types a number one key at a time.
    private func enter(_ number: String) {
        for character in number {
            press(character == "." ? "decimal point" : String(character))
        }
    }

    /// Taps the keypad key with this accessibility label. `tap()` waits for
    /// the key and fails the test if it never appears, so no separate
    /// existence check is needed; each extra query slows the recording.
    private func press(_ label: String) {
        app.buttons[label].tap()
        Thread.sleep(forTimeInterval: 0.2)
    }

    /// Stops before any calculation unless the history is unlimited: with a
    /// cap, each new entry could remove one of the user's oldest ones.
    private func requireUnlimitedHistory() throws {
        openSettingsScreen()
        let unlimited = app.switches["Unlimited"]
        XCTAssertTrue(unlimited.waitForExistence(timeout: 5), "Settings did not open")
        let isUnlimited = unlimited.value as? String == "1"
        app.buttons["Done"].tap()
        pause()
        try XCTSkipUnless(
            isUnlimited,
            "Turn on Settings > History > Unlimited before recording, so adding the walkthrough's "
                + "calculations cannot trim saved history. The test changed nothing.",
        )
    }

    /// Waits until the bottom tape row, which is always the newest entry,
    /// starts with `prefix`, so a row left by an earlier run cannot pass.
    @discardableResult
    private func expectNewestTapeRow(_ prefix: String) -> XCUIElement {
        let rows = app.buttons.matching(NSPredicate(format: "label CONTAINS ' equals '"))
        let deadline = Date().addingTimeInterval(5)
        repeat {
            let newest = rows.allElementsBoundByIndex
                .filter(\.isHittable)
                .max { $0.frame.maxY < $1.frame.maxY }
            if let newest, newest.label.hasPrefix(prefix) {
                return newest
            }
            Thread.sleep(forTimeInterval: 0.25)
        } while Date() < deadline
        XCTFail("The newest tape row does not start with \(prefix)")
        return rows.firstMatch
    }

    /// Closes an open menu or dialog by tapping the empty left end of the
    /// number display, in portrait: clear of the History menu (top left,
    /// wider than its button), the More menu (top right), the feedback
    /// dialog (centre), the tape and the keypad. The display has no tap action.
    private func tapOutside() {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.06, dy: 0.485)).tap()
    }

    /// Pauses so each step stays on screen long enough to watch.
    private func pause(_ seconds: TimeInterval = 1.5) {
        Thread.sleep(forTimeInterval: seconds)
    }
}
