import Foundation
import UIKit

/// Web and email destinations shared with the Android app.
enum Links {
    /// The app's page on plaintxtoffice.com.
    static let website = URL(
        string: "https://plaintxtoffice.com/apps/plain-text-fin-calc/",
    )!
    /// The app's own privacy policy page.
    static let privacyPolicy = URL(
        string: "https://plaintxtoffice.com/apps/plain-text-fin-calc/privacy/",
    )!
    /// The app's own Terms of Service page.
    static let terms = URL(
        string: "https://plaintxtoffice.com/apps/plain-text-fin-calc/terms/",
    )!
    /// The full user manual on GitHub, updated without an app release.
    static let userManual = URL(
        string: "https://github.com/PlainTxtOffice/plain-text-fin-calc/blob/main/docs/USER_MANUAL.md",
    )!
    /// The feedback web form, for people without an email app.
    static let feedbackForm = URL(string: "https://plaintxtoffice.com/feedback/")!
    /// Bug reports and feature requests.
    static let feedbackEmail = "feedback@plaintxtoffice.com"
}

/// What a feedback email is about; named in its subject.
enum FeedbackKind: CaseIterable {
    case bugReport
    case featureRequest

    var label: String {
        switch self {
        case .bugReport: "bug report"
        case .featureRequest: "feature request"
        }
    }
}

/// Builds the feedback email draft; the sender can see and delete all of it.
enum Feedback {
    /// The hint the Plain Text Office apps show above Report a Bug.
    static let bugReportHint = "For a bug, please include what you did and what happened."

    /// Lines under the writer's message that tell support which app
    /// version and build, system version, and device a report is about.
    /// Calculations and history are never included.
    static func details(
        version: String,
        build: String,
        systemName: String,
        systemVersion: String,
        device: String,
    ) -> String {
        let appLine = build.isEmpty
            ? "PlainTextFinCalc \(version)"
            : "PlainTextFinCalc \(version) (\(build))"
        return "\n\n---\n\(appLine)\n\(systemName) \(systemVersion)\n\(device)"
    }

    /// Subject in the form shared by the Plain Text Office apps, such as
    /// `PlainTextFinCalc bug report (iOS)`.
    static func subject(for kind: FeedbackKind) -> String {
        "PlainTextFinCalc \(kind.label) (iOS)"
    }

    /// A `mailto:` link that opens a draft addressed to the feedback address.
    static func emailURL(kind: FeedbackKind, details: String) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = Links.feedbackEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject(for: kind)),
            URLQueryItem(name: "body", value: details),
        ]
        return components.url
    }

    /// The draft link for this app and device.
    @MainActor
    static func emailURLForThisDevice(kind: FeedbackKind) -> URL? {
        emailURL(
            kind: kind,
            details: details(
                version: AppInfo.version,
                build: AppInfo.build,
                systemName: UIDevice.current.systemName,
                systemVersion: UIDevice.current.systemVersion,
                device: hardwareModel(),
            ),
        )
    }

    /// Hardware identifier such as `iPhone17,3`, after the device family.
    @MainActor
    private static func hardwareModel() -> String {
        var system = utsname()
        uname(&system)
        let machine = withUnsafeBytes(of: &system.machine) { bytes in
            String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        }
        return "\(UIDevice.current.model) (\(machine))"
    }
}

/// Facts about the running app bundle.
enum AppInfo {
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString")
            as? String ?? "unknown"
    }

    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion")
            as? String ?? ""
    }

    /// "Version 1.0.0 (3)", or only the version when there is no build.
    static func versionLine(version: String, build: String) -> String {
        build.isEmpty ? "Version \(version)" : "Version \(version) (\(build))"
    }
}
