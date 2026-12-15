@testable import PlainTextFinCalc
import Testing

/// Which layout each calculator area gets, with Android's thresholds
/// (wide 840 x 480, tablet 600 x 480), and the owner's B3 sizes.
struct CalculatorLayoutTests {
    @Test func iPadLandscapeIsWide() {
        #expect(CalculatorLayout.choose(width: 1352, height: 940) == .wide)
    }

    @Test func largeIPadPortraitIsWideBecauseItIsOver840Wide() {
        #expect(CalculatorLayout.choose(width: 1008, height: 1280) == .wide)
    }

    @Test func smallerIPadPortraitIsTabletPortrait() {
        #expect(CalculatorLayout.choose(width: 810, height: 1080) == .tabletPortrait)
    }

    @Test func halfScreenIPadWindowIsTabletPortrait() {
        #expect(CalculatorLayout.choose(width: 660, height: 940) == .tabletPortrait)
    }

    @Test func iPhoneOnItsSideStaysPhoneLandscape() {
        // Wider than 840 but shorter than 480.
        #expect(CalculatorLayout.choose(width: 932, height: 380) == .phoneLandscape)
        #expect(CalculatorLayout.choose(width: 891, height: 411) == .phoneLandscape)
    }

    @Test func iPhonePortraitStaysPhonePortrait() {
        #expect(CalculatorLayout.choose(width: 416, height: 860) == .phonePortrait)
    }

    @Test func thresholdsAreInclusive() {
        #expect(CalculatorLayout.choose(width: 840, height: 480) == .wide)
        #expect(CalculatorLayout.choose(width: 839, height: 480) == .tabletPortrait)
        #expect(CalculatorLayout.choose(width: 600, height: 480) == .tabletPortrait)
        #expect(CalculatorLayout.choose(width: 599, height: 480) == .phoneLandscape)
        #expect(CalculatorLayout.choose(width: 840, height: 479) == .phoneLandscape)
    }

    @Test func tabletLayoutsScaleDisplayAndKeysOnePointTwoFiveTimes() {
        #expect(CalculatorLayout.wide.textScale == 1.25)
        #expect(CalculatorLayout.tabletPortrait.textScale == 1.25)
        #expect(CalculatorLayout.phoneLandscape.textScale == 1)
        #expect(CalculatorLayout.phonePortrait.textScale == 1)
    }

    @Test func tabletHistoryUsesLargerText() {
        let tablet = HistoryFontSizes(expression: 20, result: 30)
        let phone = HistoryFontSizes(expression: 14, result: 20)
        #expect(CalculatorLayout.wide.historyFontSizes == tablet)
        #expect(CalculatorLayout.tabletPortrait.historyFontSizes == tablet)
        #expect(CalculatorLayout.phoneLandscape.historyFontSizes == phone)
        #expect(CalculatorLayout.phonePortrait.historyFontSizes == phone)
    }

    @Test func historyPanelTakes55PercentOfTheWidth() {
        #expect(abs(CalculatorLayout.historyPanelWidth(areaWidth: 1280) - 704) < 1e-9)
        #expect(abs(CalculatorLayout.historyPanelWidth(areaWidth: 840) - 462) < 1e-9)
    }

    @Test func wideKeyHeightFollowsTheHeightBetween48And88() {
        #expect(CalculatorLayout.wideKeyHeight(areaHeight: 800) == 88)
        #expect(CalculatorLayout.wideKeyHeight(areaHeight: 600) == 74)
        #expect(CalculatorLayout.wideKeyHeight(areaHeight: 480) == 50)
        #expect(CalculatorLayout.wideKeyHeight(areaHeight: 400) == 48)
        #expect(CalculatorLayout.wideKeyHeight(areaHeight: 1200) == 88)
    }

    @Test func wideKeypadIsFiveRowsWithGaps() {
        #expect(CalculatorLayout.wideKeypadHeight(areaHeight: 800) == 470)
        #expect(CalculatorLayout.wideKeypadHeight(areaHeight: 600) == 400)
    }

    @Test func portraitKeypadIsFive64PointRows() {
        #expect(CalculatorLayout.Metrics.portraitKeypadHeight == 350)
    }

    @Test func portraitColumnIsAtMost600Wide() {
        #expect(CalculatorLayout.portraitColumnWidth(areaWidth: 1008) == 600)
        #expect(CalculatorLayout.portraitColumnWidth(areaWidth: 560) == 560)
    }
}
