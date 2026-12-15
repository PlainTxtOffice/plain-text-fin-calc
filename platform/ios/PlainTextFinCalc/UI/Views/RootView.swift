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
    // Unfinished input survives the system ending the app in the background.
    @SceneStorage("input.tokens") private var savedTokens = ""
    @SceneStorage("input.resultPending") private var savedResultPending = false
    // The RPN stack is saved the same way; values are joined by one space.
    @SceneStorage("rpn.levels") private var savedRPNLevels = ""
    @SceneStorage("rpn.entry") private var savedRPNEntry = ""
    @SceneStorage("rpn.liftEnabled") private var savedRPNLiftEnabled = true
    @SceneStorage("rpn.keys") private var savedRPNKeys = ""
    @Environment(\.colorScheme) private var deviceScheme

    var body: some View {
        let colors = ThemeColors.colors(
            for: session.settings.theme, deviceScheme: deviceScheme,
        )
        let inputMode = session.settings.inputMode
        NavigationStack {
            GeometryReader { proxy in
                let tape = TapeView(
                    entries: session.history.entries(for: session.settings.activeSession),
                    inputMode: inputMode,
                    colors: colors,
                    formatResult: session.showResult,
                    showNumbers: session.showNumbers,
                    onSelect: session.insertResult,
                )
                let display = DisplayView(
                    expression: session.shownDisplayText,
                    plainExpression: session.displayText,
                    yRegister: session.isRPN ? session.shownYText : nil,
                    status: session.statusText,
                    colors: colors,
                )
                let layout = CalculatorLayout.choose(
                    width: proxy.size.width, height: proxy.size.height,
                )
                let metrics = CalculatorLayout.Metrics.self
                Group {
                    switch layout {
                    case .wide:
                        // Calculator on the left, History panel on the right
                        // reading top to bottom, oldest first.
                        HStack(spacing: metrics.historyPanelGap) {
                            // The display takes the height above the keypad,
                            // its result at the foot.
                            VStack(spacing: metrics.displayKeypadGap) {
                                DisplayView(
                                    expression: session.shownDisplayText,
                                    plainExpression: session.displayText,
                                    yRegister: session.isRPN ? session.shownYText : nil,
                                    status: session.statusText,
                                    colors: colors,
                                    fillsHeight: true,
                                )
                                keypad(inputMode: inputMode, colors: colors)
                                    .frame(height: CalculatorLayout.wideKeypadHeight(areaHeight: proxy.size.height))
                            }
                            TapeView(
                                entries: session.history.entries(for: session.settings.activeSession),
                                inputMode: inputMode,
                                colors: colors,
                                formatResult: session.showResult,
                                showNumbers: session.showNumbers,
                                onSelect: session.insertResult,
                                isSidePanel: true,
                            )
                            .frame(width: CalculatorLayout.historyPanelWidth(areaWidth: proxy.size.width))
                        }
                    case .tabletPortrait:
                        // History on top, the display across the full width
                        // (the owner's choice, 2026-12-14), then the keypad
                        // in a centered column.
                        VStack(spacing: 10) {
                            tape
                            display
                            keypad(inputMode: inputMode, colors: colors)
                                .frame(
                                    width: CalculatorLayout.portraitColumnWidth(areaWidth: proxy.size.width),
                                    height: metrics.portraitKeypadHeight,
                                )
                        }
                    case .phoneLandscape:
                        // History on the left, display and keypad right.
                        HStack(spacing: 10) {
                            tape.frame(width: (proxy.size.width - 10) / 2.3)
                            VStack(spacing: 10) {
                                display
                                keypad(inputMode: inputMode, colors: colors)
                            }
                        }
                    case .phonePortrait:
                        VStack(spacing: 10) {
                            tape
                            display
                            keypad(inputMode: inputMode, colors: colors)
                                .frame(height: proxy.size.height * 0.5)
                        }
                    }
                }
                .environment(\.calculatorTextScale, layout.textScale)
                .environment(\.historyFontSizes, layout.historyFontSizes)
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
        }
        .preferredColorScheme(ThemeColors.preferredScheme(for: session.settings.theme))
        .tint(colors.highlight)
        .sensoryFeedback(.error, trigger: session.statusText) { _, status in
            !status.isEmpty
        }
        .confirmationDialog(
            "Clear History?",
            isPresented: $isConfirmingClear,
            titleVisibility: .visible,
        ) {
            Button("Clear", role: .destructive) {
                session.clearHistory()
            }
        } message: {
            Text("Remove all saved calculations from this device?")
        }
        .alert("Start Session", isPresented: $namingSession) {
            TextField("Session name", text: $sessionName)
            Button("Cancel", role: .cancel) {}
            Button("Start Session") {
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
        // Hardware keyboards type straight into the keypad through a UIKit
        // first responder; SwiftUI focus never reached it on a real iPad.
        .background {
            HardwareKeyCatcher(isRPN: session.isRPN, onAction: pressHardwareKey)
                .frame(width: 0, height: 0)
        }
        .onAppear {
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

    private func keypad(inputMode: InputMode, colors: ThemeColors) -> some View {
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
                    preview: SharePreview("PlainTextFinCalc history"),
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
            Button("Settings", systemImage: "gearshape") {
                isShowingSettings = true
            }
            .accessibilityIdentifier("settingsButton")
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

    private func pressHardwareKey(_ action: HardwareKeyAction) {
        switch action {
        case .symbol(let symbol): session.addSymbol(symbol)
        case .evaluate: session.evaluate()
        case .clear: session.clear()
        case .backspace: session.backspace()
        }
    }
}
/// History exported as a shareable CSV file.
private struct HistoryCSV: Transferable {
    let text: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) {
            Data($0.text.utf8)
        }
        .suggestedFileName("plain-text-fin-calc-history.csv")
    }
}

private struct TapeText: Transferable {
    let text: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .plainText) { Data($0.text.utf8) }
            .suggestedFileName("plain-text-fin-calc-history.txt")
    }
}
