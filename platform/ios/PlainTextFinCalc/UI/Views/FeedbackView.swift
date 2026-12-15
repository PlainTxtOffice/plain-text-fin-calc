import SwiftUI

/// Lets the user draft a bug report or feature request email, or open the
/// web form. Pushed from Settings and About; the calculator screen has no
/// feedback button (the owner's exception for this app).
struct FeedbackView: View {
    @Environment(\.openURL) private var openURL
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section {
                Text(
                    "Found a problem or have an idea? Report a Bug and Request a Feature "
                        + "open a draft in your email app with your app version, iOS version, "
                        + "and device model filled in. Your calculations are not included. "
                        + "Use the Web Form opens a form in your browser. "
                        + "Nothing is sent unless you send it.",
                )
                Text(Feedback.bugReportHint)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("feedbackBugReportHint")
            }
            Section {
                Button("Report a Bug", systemImage: "ladybug") { sendEmail(.bugReport) }
                    .accessibilityIdentifier("feedbackReportBugButton")
                Button("Request a Feature", systemImage: "lightbulb") {
                    sendEmail(.featureRequest)
                }
                .accessibilityIdentifier("feedbackRequestFeatureButton")
                Button("Use the Web Form", systemImage: "safari") {
                    open(
                        Links.feedbackForm,
                        failure: "The web form couldn’t be opened. Use Report a Bug "
                            + "or Request a Feature to write an email instead.",
                    )
                }
                .accessibilityIdentifier("feedbackWebFormButton")
            } footer: {
                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("feedbackError")
                }
            }
        }
        .navigationTitle("Send Feedback")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func sendEmail(_ kind: FeedbackKind) {
        let failure = "No email app is set up on this device. Use the web form, "
            + "or write to \(Links.feedbackEmail)."
        guard let url = Feedback.emailURLForThisDevice(kind: kind) else {
            errorMessage = failure
            return
        }
        open(url, failure: failure)
    }

    private func open(_ url: URL, failure: String) {
        openURL(url) { accepted in
            errorMessage = accepted ? nil : failure
        }
    }
}

#Preview {
    NavigationStack { FeedbackView() }
}
