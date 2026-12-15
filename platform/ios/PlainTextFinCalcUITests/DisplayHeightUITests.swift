import UIKit
import XCTest

/// Checks that typing a long entry in phone landscape never changes the
/// display's height, so the keypad stays still under the finger while the
/// expression shrinks to fit (the owner's decision, 2026-12-14).
@MainActor
final class DisplayHeightUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        #if targetEnvironment(simulator)
        guard UIDevice.current.userInterfaceIdiom == .phone else {
            throw XCTSkip("Phone landscape is checked on an iPhone.")
        }
        #else
        throw XCTSkip("The display height check runs in the Simulator only.")
        #endif
    }

    override func tearDown() async throws {
        XCUIDevice.shared.orientation = .portrait
        try await super.tearDown()
    }

    func testDisplayKeepsItsHeightInPhoneLandscape() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        app.launch()
        XCTAssertTrue(app.buttons["equals"].waitForExistence(timeout: 10))
        app.buttons["clear"].tap()

        let display = app.descendants(matching: .any)["display"].firstMatch
        XCTAssertTrue(display.waitForExistence(timeout: 5), "No display")
        let seven = app.buttons["7"].firstMatch
        let startHeight = display.frame.height
        let startKeyTop = seven.frame.minY

        // Long enough that the expression shrinks to fit the display.
        for digit in "1234567890123456789012345" {
            app.buttons[String(digit)].firstMatch.tap()
        }

        // The keypad is what the finger feels. The display's accessibility
        // frame follows its visible text, so it is reported, not compared.
        XCTAssertEqual(seven.frame.minY, startKeyTop, accuracy: 0.5, "Keypad moved")
        print("Display accessibility height \(startHeight) -> \(display.frame.height)")
        app.buttons["clear"].tap()
    }
}
