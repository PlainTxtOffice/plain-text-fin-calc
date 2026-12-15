import SwiftUI

/// One link row of the About screen, in the order Plain Text Office apps
/// share: Website, Privacy Policy, Terms of Service, User Manual, then
/// Send Feedback.
enum AboutRow: CaseIterable {
    case website
    case privacyPolicy
    case termsOfService
    case userManual
    case sendFeedback

    /// The page the row opens, or nil for Send Feedback, which opens the
    /// feedback screen.
    var url: URL? {
        switch self {
        case .website: Links.website
        case .privacyPolicy: Links.privacyPolicy
        case .termsOfService: Links.terms
        case .userManual: Links.userManual
        case .sendFeedback: nil
        }
    }

    var title: String {
        switch self {
        case .website: "Website"
        case .privacyPolicy: "Privacy Policy"
        case .termsOfService: "Terms of Service"
        case .userManual: "User Manual"
        case .sendFeedback: "Send Feedback"
        }
    }

    var symbol: String {
        switch self {
        case .website: "globe"
        case .privacyPolicy: "hand.raised"
        case .termsOfService: "doc.text"
        case .userManual: "book"
        case .sendFeedback: "envelope"
        }
    }
}

/// The About screen: icon, name, version and build, links, and license.
struct AboutView: View {
    @Environment(\.openURL) private var openURL
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    Image("AboutIcon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 96, height: 96)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .accessibilityHidden(true)
                    Text(verbatim: "PlainTextFinCalc")
                        .font(.title2.bold())
                    Text(verbatim: AppInfo.versionLine(
                        version: AppInfo.version, build: AppInfo.build,
                    ))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("aboutVersion")
                    Text("A high precision calculator for financial and everyday tasks.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
                .listRowBackground(Color.clear)
            }
            Section {
                ForEach(AboutRow.allCases, id: \.self) { row in
                    if row == .sendFeedback {
                        NavigationLink {
                            FeedbackView()
                        } label: {
                            Label(row.title, systemImage: row.symbol)
                        }
                    } else {
                        Button(row.title, systemImage: row.symbol) { open(row) }
                    }
                }
            } footer: {
                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                }
            }
            Section {
                Text(
                    "Open source under the MIT License\n"
                        + "© 2026 Plain Text Office LLC",
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func open(_ row: AboutRow) {
        guard let url = row.url else { return }
        openURL(url) { accepted in
            errorMessage = accepted
                ? nil
                : "The page couldn’t be opened. Visit plaintxtoffice.com in your browser instead."
        }
    }
}

#Preview {
    NavigationStack { AboutView() }
}
