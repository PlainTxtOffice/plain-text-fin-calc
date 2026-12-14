import Foundation
import StoreKit

/// Tells a TestFlight build from an App Store build. Both are the same
/// Release binary, so the difference is only known at run time.
enum BuildChannel {
    /// Debug-only launch argument that shows the TestFlight controls in
    /// previews and UI tests. It has no effect in a Release build.
    static let testFlightArgument = "-showTestFlightFeedback"

    /// True when testers installed this build through TestFlight. False on
    /// the App Store, and whenever the App Store cannot say which one it is.
    static func isTestFlight() async -> Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains(testFlightArgument)
        #else
        // TestFlight builds are signed by the App Store's sandbox environment
        // and App Store builds by production. Only the environment is read,
        // so an unverified result is good enough.
        guard let result = try? await AppTransaction.shared else { return false }
        return result.unsafePayloadValue.environment == .sandbox
        #endif
    }
}
