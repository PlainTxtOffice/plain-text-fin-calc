/// Appearance, stored as "system", "light", or "dark". System follows the
/// device's Light or Dark setting.
enum Theme: String, CaseIterable, Sendable {
    case system
    case light
    case dark

    static let defaultTheme = Theme.system

    /// The name shown in Settings.
    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}

/// How calculations are entered, stored as "algebraic" or "rpn".
enum InputMode: String, CaseIterable, Sendable {
    case algebraic
    case rpn
}

/// User-configurable application settings.
struct Settings: Equatable, Sendable {
    /// Decimal places shown for results; nil means full precision.
    var decimalPlaces: Int?
    /// Commas between thousands in numbers on screen (1,234,567.89);
    /// copies, exports, and saved data stay plain. On by default.
    var thousandsCommas = true
    /// Appearance: System, Light, or Dark.
    var theme: Theme = .defaultTheme
    /// Maximum retained history entries; nil means unlimited.
    var maxHistoryEntries: Int? = History.defaultCap
    /// Algebraic entry or reverse Polish notation.
    var inputMode: InputMode = .algebraic
    var activeSession: TapeSession? = nil
}
