import XCTest

/// Checks the Settings Appearance row (System, Light, Dark) at large text
/// sizes, where a small phone has the least room for the three choices.
///
/// Skipped unless the test runner's environment sets `APPEARANCE_CHECK=1`
/// (run `xcodebuild` with `TEST_RUNNER_APPEARANCE_CHECK=1`). Each size is
/// launched with its own text size and leaves a screenshot attachment named
/// `appearance-<size>` to look at; nothing is saved or changed in the app.
@MainActor
final class AppearanceRowUITests: XCTestCase {
    private static let sizes = [
        "UICTContentSizeCategoryXXXL",
        "UICTContentSizeCategoryAccessibilityL",
        "UICTContentSizeCategoryAccessibilityXXXL",
    ]

    override func setUp() async throws {
        continueAfterFailure = false
        #if targetEnvironment(simulator)
        guard ProcessInfo.processInfo.environment["APPEARANCE_CHECK"] == "1" else {
            throw XCTSkip("Set TEST_RUNNER_APPEARANCE_CHECK=1 to check the Appearance row.")
        }
        #else
        throw XCTSkip("The Appearance row check runs in the Simulator only.")
        #endif
    }

    func testChoicesStayOnOneRowAtLargeText() throws {
        XCUIDevice.shared.orientation = .portrait
        for size in Self.sizes {
            let app = XCUIApplication()
            app.launchArguments = ["-UIPreferredContentSizeCategoryName", size]
            app.launch()
            app.buttons["settingsButton"].tap()
            XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 5))

            let choices = ["System", "Light", "Dark"].map { app.buttons[$0].firstMatch }
            var swipes = 0
            while !(choices[0].exists && choices[0].isHittable), swipes < 8 {
                app.swipeUp()
                swipes += 1
            }
            let frames = choices.map(\.frame)
            for (choice, frame) in zip(["System", "Light", "Dark"], frames) {
                XCTAssertFalse(frame.isEmpty, "\(choice) is missing at \(size)")
                XCTAssertEqual(frame.minY, frames[0].minY, accuracy: 1, "\(choice) left the row at \(size)")
                XCTAssertEqual(frame.height, frames[0].height, accuracy: 1, "\(choice) is taller at \(size)")
            }

            let shot = XCTAttachment(screenshot: app.screenshot())
            shot.name = "appearance-\(size)"
            shot.lifetime = .keepAlways
            add(shot)
            app.terminate()
        }
    }
}
