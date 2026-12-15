import Foundation
import SwiftUI
import Testing

@testable import PlainTextFinCalc

@Suite("Feedback email")
struct FeedbackTests {
    @Test func detailsNameAppBuildSystemAndDevice() {
        #expect(
            Feedback.details(
                version: "1.1.0",
                build: "8",
                systemName: "iOS",
                systemVersion: "26.4",
                device: "iPhone (iPhone17,3)",
            ) == "\n\n---\nPlainTextFinCalc 1.1.0 (8)\niOS 26.4\niPhone (iPhone17,3)",
        )
    }

    @Test func detailsLeaveOutAMissingBuild() {
        #expect(
            Feedback.details(
                version: "1.1.0", build: "", systemName: "iOS",
                systemVersion: "26.4", device: "iPhone",
            ) == "\n\n---\nPlainTextFinCalc 1.1.0\niOS 26.4\niPhone",
        )
    }

    @Test(arguments: [
        (FeedbackKind.bugReport, "PlainTextFinCalc bug report (iOS)"),
        (FeedbackKind.featureRequest, "PlainTextFinCalc feature request (iOS)"),
    ])
    func emailDraftNamesItsKind(kind: FeedbackKind, subject: String) throws {
        let url = try #require(Feedback.emailURL(kind: kind, details: "\n\n---\nFin Calc"))
        #expect(url.scheme == "mailto")
        let components = try #require(
            URLComponents(url: url, resolvingAgainstBaseURL: false),
        )
        #expect(components.path == "feedback@plaintxtoffice.com")
        #expect(components.queryItems == [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: "\n\n---\nFin Calc"),
        ])
    }

    @Test func bugReportHintUsesTheSharedWording() {
        #expect(Feedback.bugReportHint == "For a bug, please include what you did and what happened.")
    }

    @Test func webFormIsTheFeedbackPage() {
        #expect(Links.feedbackForm.absoluteString == "https://plaintxtoffice.com/feedback/")
    }
}

@Suite("About screen")
struct AboutTests {
    @Test func rowsFollowTheSharedOrder() {
        #expect(AboutRow.allCases.map(\.title) == [
            "Website", "Privacy Policy", "Terms of Service", "User Manual", "Send Feedback",
        ])
    }

    @Test func rowsOpenTheAppsOwnPages() {
        #expect(AboutRow.website.url?.absoluteString
            == "https://plaintxtoffice.com/apps/plain-text-fin-calc/")
        #expect(AboutRow.privacyPolicy.url?.absoluteString
            == "https://plaintxtoffice.com/apps/plain-text-fin-calc/privacy/")
        #expect(AboutRow.termsOfService.url?.absoluteString
            == "https://plaintxtoffice.com/apps/plain-text-fin-calc/terms/")
        #expect(AboutRow.userManual.url?.absoluteString
            == "https://github.com/PlainTxtOffice/plain-text-fin-calc/blob/main/docs/USER_MANUAL.md")
        #expect(AboutRow.sendFeedback.url == nil)
    }

    @Test func versionLineShowsTheBuild() {
        #expect(AppInfo.versionLine(version: "1.1.0", build: "8") == "Version 1.1.0 (8)")
        #expect(AppInfo.versionLine(version: "1.1.0", build: "") == "Version 1.1.0")
    }
}

@Suite("Appearance")
struct AppearanceTests {
    @Test func choicesAreSystemLightDarkWithSystemFirst() {
        #expect(Theme.allCases.map(\.title) == ["System", "Light", "Dark"])
        #expect(Settings().theme == .system)
    }

    @Test func systemFollowsTheDevice() {
        #expect(ThemeColors.preferredScheme(for: .system) == nil)
        #expect(ThemeColors.preferredScheme(for: .dark) == .dark)
        #expect(ThemeColors.preferredScheme(for: .light) == .light)
        #expect(ThemeColors.colors(for: .system, deviceScheme: .dark).colorScheme == .dark)
        #expect(ThemeColors.colors(for: .system, deviceScheme: .light).colorScheme == .light)
        #expect(ThemeColors.colors(for: .light, deviceScheme: .dark).colorScheme == .light)
    }
}

@Suite("History cap from Settings")
struct HistoryCapTests {
    @Test func capIsKeptInRange() {
        #expect(History.cap(requested: 500, unlimited: false) == 500)
        #expect(History.cap(requested: 0, unlimited: false) == History.minCap)
        #expect(History.cap(requested: 99_999, unlimited: false) == History.maxCap)
        #expect(History.cap(requested: 500, unlimited: true) == nil)
    }
}
