/// How the calculator screen arranges the history, display, and keypad.
///
/// Chosen from the size of the calculator's area in points, never from the
/// device or its orientation, with the same thresholds as Android's dp
/// (Android commits a70b572 and 7d9dc1e), so a resizable iPad window gets the layout that
/// fits it. Every size lives in `Metrics`. The owner chose the proportions
/// on 2026-12-14 (option B3): the History panel is the main pane.
enum CalculatorLayout: Equatable {
    /// Display and keypad on the left, a "History" panel on the right that
    /// reads top to bottom, oldest first: wide iPad windows (the owner's
    /// option B, 2026-12-14).
    case wide
    /// History on top with the newest result just above the display, the
    /// display across the full width, then the keypad in a centered column:
    /// iPad portrait and narrower iPad windows.
    case tabletPortrait
    /// History on the left, display and keypad on the right: iPhone
    /// landscape.
    case phoneLandscape
    /// History, display, and keypad stacked: iPhone portrait.
    case phonePortrait

    /// Every size the layouts use, in points.
    enum Metrics {
        /// Narrowest area that gets the wide layout.
        static let wideMinWidth = 840.0
        /// Narrowest area that gets the tablet portrait layout.
        static let tabletMinWidth = 600.0
        /// Shortest area that gets either tablet layout; a phone on its side
        /// is shorter.
        static let tabletMinHeight = 480.0
        /// Share of the area's width the wide layout's History panel takes.
        static let historyPanelWidthShare = 0.55
        /// Gap between the wide layout's left pane and History panel.
        static let historyPanelGap = 12.0
        /// Gap between the display box and the keypad in the wide layout.
        static let displayKeypadGap = 8.0
        /// Widest the tablet portrait layout's keypad column gets.
        static let portraitColumnMaxWidth = 600.0
        /// Height of the tablet portrait keypad: five 64-point rows.
        static let portraitKeypadHeight = 350.0
        /// Space around each wide-layout key: 3 on every side, 6 per row.
        static let wideKeyRowGap = 6.0
        /// Height the wide layout keeps for everything but the keys.
        static let wideNonKeyHeight = 200.0
        /// Smallest and largest wide-layout key height.
        static let wideKeyMinHeight = 48.0
        static let wideKeyMaxHeight = 88.0
        /// Size of the History panel heading.
        static let historyHeadingSize = 20.0
        /// Display and key text size on both tablet layouts compared with
        /// phones.
        static let tabletTextScale = 1.25
        /// History expression and result text on both tablet layouts, 1.5
        /// times the phone size.
        static let tabletHistoryExpressionSize = 20.0
        static let tabletHistoryResultSize = 30.0
        /// History expression and result text on phones.
        static let phoneHistoryExpressionSize = 14.0
        static let phoneHistoryResultSize = 20.0
    }

    /// Picks the layout for an area of this size, in this order: wide,
    /// tablet portrait, phone landscape, phone portrait.
    static func choose(width: Double, height: Double) -> CalculatorLayout {
        if width >= Metrics.wideMinWidth, height >= Metrics.tabletMinHeight {
            return .wide
        }
        if width >= Metrics.tabletMinWidth, height >= Metrics.tabletMinHeight {
            return .tabletPortrait
        }
        return width > height ? .phoneLandscape : .phonePortrait
    }

    /// How much larger the display and key text is in this layout.
    var textScale: Double {
        switch self {
        case .wide, .tabletPortrait: Metrics.tabletTextScale
        case .phoneLandscape, .phonePortrait: 1
        }
    }

    /// History text sizes in points: (expression, result).
    var historyFontSizes: HistoryFontSizes {
        switch self {
        case .wide, .tabletPortrait:
            HistoryFontSizes(
                expression: Metrics.tabletHistoryExpressionSize,
                result: Metrics.tabletHistoryResultSize,
            )
        case .phoneLandscape, .phonePortrait:
            HistoryFontSizes(
                expression: Metrics.phoneHistoryExpressionSize,
                result: Metrics.phoneHistoryResultSize,
            )
        }
    }

    /// Width of the wide layout's History panel in an area this wide.
    static func historyPanelWidth(areaWidth: Double) -> Double {
        areaWidth * Metrics.historyPanelWidthShare
    }

    /// Height of one wide-layout key in an area this high: the height left
    /// after 200 points, shared by five rows less their 6-point gaps, kept
    /// between 48 and 88.
    static func wideKeyHeight(areaHeight: Double) -> Double {
        let share = (areaHeight - Metrics.wideNonKeyHeight) / 5 - Metrics.wideKeyRowGap
        return min(max(share, Metrics.wideKeyMinHeight), Metrics.wideKeyMaxHeight)
    }

    /// Height of the wide-layout keypad: five rows of keys with their gaps.
    static func wideKeypadHeight(areaHeight: Double) -> Double {
        5 * (wideKeyHeight(areaHeight: areaHeight) + Metrics.wideKeyRowGap)
    }

    /// Width of the tablet portrait keypad column in an area
    /// this wide.
    static func portraitColumnWidth(areaWidth: Double) -> Double {
        min(areaWidth, Metrics.portraitColumnMaxWidth)
    }
}

/// Text sizes of one history row, in points.
struct HistoryFontSizes: Equatable {
    var expression: Double
    var result: Double
}
