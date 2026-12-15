import SwiftUI

extension EnvironmentValues {
    /// How much larger the display and key text is than on a phone:
    /// `CalculatorLayout.textScale` for the current layout.
    @Entry var calculatorTextScale: Double = 1
    /// History row text sizes: `CalculatorLayout.historyFontSizes`.
    @Entry var historyFontSizes = CalculatorLayout.phonePortrait.historyFontSizes
}
