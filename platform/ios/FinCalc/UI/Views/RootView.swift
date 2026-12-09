import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

/// Main calculator screen assembling tape, display, and keypad.
struct RootView: View {
    let session: CalculatorSession

    @State private var namingSession = false
    @State private var sessionName = ""
    @State private var isShowingSettings = false
    @State private var isConfirmingClear = false
    @State private var isChoosingFeedback = false
    @State private var isShowingNoMail = false
    // Unfinished input survives the system ending the app in the background.
    @SceneStorage("input.tokens") private var savedTokens = ""
    @SceneStorage("input.resultPending") private var savedResultPending = false
    // The RPN stack is saved the same way; values are joined by one space.
    @SceneStorage("rpn.levels") private var savedRPNLevels = ""
    @SceneStorage("rpn.entry") private var savedRPNEntry = ""
    @SceneStorage("rpn.liftEnabled") private var savedRPNLiftEnabled = true
    @SceneStorage("rpn.keys") private var savedRPNKeys = ""
    @Environment(\.openURL) private var openURL
    @FocusState private var hasKeyboardFocus: Bool

    var body: some View {
        let colors = ThemeColors.colors(for: session.settings.theme)
        let inputMode = session.settings.inputMode
        NavigationStack {
            GeometryReader { proxy in
                layout(size: proxy.size, colors: colors, inputMode: inputMode)
            }
            .safeAreaInset(edge: .top, alignment: .leading) {
                if let tape = session.settings.activeSession {
                    Text(verbatim: tape.name)
                        .font(.headline)
                        .lineLimit(1)
                        .accessibilityAddTraits(.isHeader)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
            .background(colors.window)
            .navigationTitle("PlainTextFinCalc")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(colors.window, for: .navigationBar)
            .toolbar { toolbarContent }
            .testFlightFeedbackButton { isChoosingFeedback = true }
        }
        .preferredColorScheme(colors.colorScheme)
        .tint(colors.highlight)
        .sensoryFeedback(.error, trigger: session.statusText) { _, status in
            !status.isEmpty
        }
        .confirmationDialog(
            "Clear All History?",
            isPresented: $isConfirmingClear,
            titleVisibility: .visible,
        ) {
            Button("Clear History", role: .destructive) {
                session.clearHistory()
            }
        } message: {
            Text("This removes every saved calculation from the tape.")
        }
        .confirmationDialog(
            "Send Feedback",
            isPresented: $isChoosingFeedback,
            titleVisibility: .visible,
        ) {
            Button("Email") { emailFeedback() }
            Button("Contact Form") { openURL(Links.contact) }
        } message: {
            Text(
                "Send a bug report or feature request by email or with "
                    + "the contact form on our website.",
            )
        }
        .alert("Send Feedback", isPresented: $isShowingNoMail) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(
                "No email app is available. Send bug reports and feature "
                    + "requests to\n\(Links.feedbackEmail)",
            )
        }
        .alert("Start Session", isPresented: $namingSession) {
            TextField("Session name", text: $sessionName)
            Button("Cancel", role: .cancel) {}
            Button("Start") {
                if let tape = TapeSession(name: sessionName) {
                    session.setTapeSession(tape)
                }
            }
            .disabled(sessionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(settings: session.settings) { settings in
                session.applySettings(settings)
            }
        }
        // Hardware keyboards (iPad, simulator) type straight into the keypad.
        .focusable()
        .focused($hasKeyboardFocus)
        .focusEffectDisabled()
        .onKeyPress(phases: .down, action: pressHardwareKey)
        .onAppear {
            hasKeyboardFocus = true
            restoreSavedInput()
        }
        .onChange(of: session.inputTokens) { _, tokens in
            savedTokens = tokens.joined(separator: " ")
        }
        .onChange(of: session.hasPendingResult) { _, pending in
            savedResultPending = pending
        }
        .onChange(of: session.rpnLevels) { _, levels in
            savedRPNLevels = levels.joined(separator: " ")
        }
        .onChange(of: session.rpnEntry) { _, entry in
            savedRPNEntry = entry
        }
        .onChange(of: session.rpnLiftEnabled) { _, liftEnabled in
            savedRPNLiftEnabled = liftEnabled
        }
        .onChange(of: session.rpnKeys) { _, keys in
            savedRPNKeys = keys.joined(separator: " ")
        }
        // A mode change empties both inputs; rewrite every saved value so
        // none is left over from the other mode.
        .onChange(of: session.settings.inputMode) {
            store(session.savedInput)
        }
    }

    // The layout is split into small typed pieces because one large
    // expression in `body` timed out the compiler's type checker.
    @ViewBuilder
    private func layout(size: CGSize, colors: ThemeColors, inputMode: InputMode) -> some View {
        if size.width > size.height {
            // Landscape: tape on the left, display and keypad right.
            HStack(spacing: 10) {
                tape(colors: colors, inputMode: inputMode)
                    .frame(width: (size.width - 10) / 2.3)
                VStack(spacing: 10) {
                    display(colors: colors)
                    keypad(colors: colors, inputMode: inputMode)
                }
            }
        } else {
            VStack(spacing: 10) {
                tape(colors: colors, inputMode: inputMode)
                display(colors: colors)
                keypad(colors: colors, inputMode: inputMode)
                    .frame(height: size.height * 0.5)
            }
        }
    }

    private func tape(colors: ThemeColors, inputMode: InputMode) -> TapeView {
        TapeView(
            entries: session.history.entries(for: session.settings.activeSession),
            inputMode: inputMode,
            colors: colors,
            formatResult: session.formatResult,
            onSelect: session.insertResult,
        )
    }

    private func display(colors: ThemeColors) -> DisplayView {
        DisplayView(
            expression: session.displayText,
            yRegister: session.isRPN ? session.rpnYText : nil,
            status: session.statusText,
            colors: colors,
        )
    }

    private func keypad(colors: ThemeColors, inputMode: InputMode) -> KeypadView {
        KeypadView(inputMode: inputMode, colors: colors, onKey: press)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Menu("History", systemImage: "clock.arrow.circlepath") {
                Button("Start Session…", systemImage: "plus") {
                    sessionName = ""
                    namingSession = true
                }
                if session.settings.activeSession != nil {
                    Button("End Session") { session.setTapeSession(nil) }
                }
                ShareLink(
                    item: TapeText(text: HistoryExport.formatText(
                        session.history, session: session.settings.activeSession,
                    )),
                    preview: SharePreview("Calculator tape"),
                ) {
                    Label("Export Text", systemImage: "doc.plaintext")
                }
                ShareLink(
                    item: HistoryCSV(
                        text: HistoryExport.formatCSV(session.history),
                    ),
                    preview: SharePreview("PlainTextFinCalc history"),
                ) {
                    Label("Export CSV", systemImage: "square.and.arrow.up")
                }
                .disabled(session.history.entries.isEmpty)
                Button(
                    "Clear History",
                    systemImage: "trash",
                    role: .destructive,
                ) {
                    isConfirmingClear = true
                }
                .disabled(session.history.entries.isEmpty)
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu("More", systemImage: "ellipsis.circle") {
                Button("Settings", systemImage: "gearshape") {
                    isShowingSettings = true
                }
                Button("Send Feedback", systemImage: "envelope") {
                    isChoosingFeedback = true
                }
                Button("Privacy Policy", systemImage: "hand.raised") {
                    openURL(Links.privacyPolicy)
                }
            }
        }
    }

    /// Open an email draft, or show the address when no mail app can.
    private func emailFeedback() {
        guard let url = Feedback.emailURLForThisDevice() else {
            isShowingNoMail = true
            return
        }
        openURL(url) { accepted in
            if !accepted { isShowingNoMail = true }
        }
    }

    /// Restore the active mode's saved input, then rewrite all saved values
    /// from the session so stale values of the other mode are cleared.
    private func restoreSavedInput() {
        let saved = SavedInput(
            tokens: savedTokens,
            resultPending: savedResultPending,
            rpnLevels: savedRPNLevels,
            rpnEntry: savedRPNEntry,
            rpnLiftEnabled: savedRPNLiftEnabled,
            rpnKeys: savedRPNKeys,
        )
        store(session.restoreSavedInput(saved))
    }

    private func store(_ input: SavedInput) {
        savedTokens = input.tokens
        savedResultPending = input.resultPending
        savedRPNLevels = input.rpnLevels
        savedRPNEntry = input.rpnEntry
        savedRPNLiftEnabled = input.rpnLiftEnabled
        savedRPNKeys = input.rpnKeys
    }

    private func press(_ key: KeypadKey) {
        switch key {
        case .symbol(let symbol): session.addSymbol(symbol)
        case .evaluate: session.evaluate()
        case .clear: session.clear()
        case .backspace: session.backspace()
        case .toggleSign: session.toggleSign()
        case .enter: session.enter()
        case .swap: session.swap()
        case .drop: session.drop()
        }
    }

    private func pressHardwareKey(_ keyPress: KeyPress) -> KeyPress.Result {
        switch keyPress.key {
        case .return:
            session.evaluate()
        case .escape:
            session.clear()
        case .delete:
            session.backspace()
        default:
            let character = keyPress.characters
            // The RPN keypad has no parentheses.
            if session.isRPN, character == "(" || character == ")" {
                return .ignored
            }
            if character.lowercased() == "l" {
                session.addSymbol("log")
            } else if "0123456789.+-*/^()".contains(character),
                      character.count == 1
            {
                session.addSymbol(character)
            } else {
                return .ignored
            }
        }
        return .handled
    }
}

/// History exported as a shareable CSV file.
private struct HistoryCSV: Transferable {
    let text: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) {
            Data($0.text.utf8)
        }
        .suggestedFileName("history.csv")
    }
}

private struct TapeText: Transferable {
    let text: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .plainText) { Data($0.text.utf8) }
            .suggestedFileName("tape.txt")
    }
}
