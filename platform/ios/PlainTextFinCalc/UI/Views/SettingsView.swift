import SwiftUI

/// Explain calculation precision and edit display preferences and history
/// cap. Each change applies at once; the history cap applies when Settings
/// closes, so typing a number never trims history part way through.
struct SettingsView: View {
    let onSave: (Settings) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: Settings
    @State private var isUnlimited: Bool
    @State private var historyCap: Int

    init(settings: Settings, onSave: @escaping (Settings) -> Void) {
        self.onSave = onSave
        _draft = State(initialValue: settings)
        _isUnlimited = State(initialValue: settings.maxHistoryEntries == nil)
        _historyCap = State(
            initialValue: settings.maxHistoryEntries ?? History.defaultCap,
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent(
                        "Precision",
                        value: "\(DecimalMath.precision) significant digits",
                    )
                } header: {
                    Text("Calculations and stored results")
                } footer: {
                    Text(
                        "Significant digits count across the whole number. "
                            + "Saved results retain calculation precision when reused.",
                    )
                }
                Section {
                    Picker("Decimal places shown", selection: $draft.decimalPlaces) {
                        Text("All stored digits").tag(Int?.none)
                        ForEach(0...Formatting.maxDecimalPlaces, id: \.self) {
                            places in
                            Text("\(places)").tag(Int?.some(places))
                        }
                    }
                    Toggle("Commas in numbers", isOn: $draft.thousandsCommas)
                        .accessibilityIdentifier("thousandsCommasToggle")
                } header: {
                    Text("Result display")
                } footer: {
                    Text(
                        "Applies to results shown in the calculator and history. "
                            + "Display rounding does not change saved results or later calculations. "
                            + "Commas appear on screen only. Copied and exported numbers stay plain.",
                    )
                }
                Section {
                    Picker("Input mode", selection: $draft.inputMode) {
                        Text("Algebraic").tag(InputMode.algebraic)
                        Text("RPN (reverse Polish notation)")
                            .tag(InputMode.rpn)
                    }
                } header: {
                    Text("Input")
                } footer: {
                    Text(
                        "In RPN mode, numbers go onto a stack with ENTER and "
                            + "each operator uses the last two numbers. "
                            + "Changing the input mode clears the number "
                            + "being entered and the stack. History is kept.",
                    )
                }
                Section("Appearance") {
                    Picker("Appearance", selection: $draft.theme) {
                        ForEach(Theme.allCases, id: \.self) { theme in
                            Text(theme.title).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .accessibilityIdentifier("appearancePicker")
                }
                Section {
                    Toggle("Unlimited", isOn: $isUnlimited)
                    if !isUnlimited {
                        LabeledContent("Max entries") {
                            TextField(
                                "Max entries",
                                value: $historyCap,
                                format: .number.grouping(.never),
                            )
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        }
                    }
                } header: {
                    Text("History")
                } footer: {
                    Text(
                        "Keep \(History.minCap) to \(History.maxCap) entries. "
                            + "The oldest calculations are removed first. "
                            + "A new limit applies when you close Settings.",
                    )
                }
                Section {
                    NavigationLink {
                        FeedbackView()
                    } label: {
                        Label("Send Feedback", systemImage: "envelope")
                    }
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About", systemImage: "info.circle")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onChange(of: draft) {
                onSave(selectedSettings(includingHistoryCap: false))
            }
        }
        // The sheet closing, by Done or a swipe, applies the history cap.
        .onDisappear { onSave(selectedSettings(includingHistoryCap: true)) }
    }

    /// Return the edited settings. With `includingHistoryCap`, the edited
    /// cap clamped to range; otherwise the cap Settings opened with.
    private func selectedSettings(includingHistoryCap: Bool) -> Settings {
        var settings = draft
        if includingHistoryCap {
            settings.maxHistoryEntries = History.cap(
                requested: historyCap, unlimited: isUnlimited,
            )
        }
        return settings
    }
}
