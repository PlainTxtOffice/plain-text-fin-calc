package com.plaintxtoffice.fincalc.ui

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class WindowLayoutTest {
    @Test
    fun phonesKeepTheirLayouts() {
        assertEquals(LayoutKind.PHONE_PORTRAIT, WindowLayout.kind(411, 891))
        assertEquals(LayoutKind.PHONE_PORTRAIT, WindowLayout.kind(360, 640))
        // A phone on its side is wider than 840 dp but too short for the wide layout.
        assertEquals(LayoutKind.PHONE_LANDSCAPE, WindowLayout.kind(891, 411))
        assertEquals(LayoutKind.PHONE_LANDSCAPE, WindowLayout.kind(640, 360))
    }

    @Test
    fun tabletOnItsSideGetsTheWideLayout() {
        assertEquals(LayoutKind.WIDE, WindowLayout.kind(1280, 800))
        assertEquals(LayoutKind.WIDE, WindowLayout.kind(840, 480))
    }

    @Test
    fun uprightTabletAndOpenFoldableGetTheTabletPortraitLayout() {
        assertEquals(LayoutKind.TABLET_PORTRAIT, WindowLayout.kind(800, 1280))
        assertEquals(LayoutKind.TABLET_PORTRAIT, WindowLayout.kind(673, 841))
        assertEquals(LayoutKind.TABLET_PORTRAIT, WindowLayout.kind(839, 1000))
    }

    @Test
    fun widthNotOrientationDecides() {
        // A square-ish wide window is wide even though it is barely landscape.
        assertEquals(LayoutKind.WIDE, WindowLayout.kind(900, 880))
        // A narrow split-screen pane on a tablet gets the phone layout.
        assertEquals(LayoutKind.PHONE_PORTRAIT, WindowLayout.kind(500, 800))
    }

    @Test
    fun onlyTheWideLayoutStartsHistoryAtTheTop() {
        assertTrue(WindowLayout.historyFromTop(LayoutKind.WIDE))
        assertFalse(WindowLayout.historyFromTop(LayoutKind.TABLET_PORTRAIT))
        assertFalse(WindowLayout.historyFromTop(LayoutKind.PHONE_PORTRAIT))
        assertFalse(WindowLayout.historyFromTop(LayoutKind.PHONE_LANDSCAPE))
    }

    @Test
    fun tabletTextIsLargerAndPhoneTextUnchanged() {
        assertEquals(1.25f, WindowLayout.textScale(LayoutKind.WIDE), 0f)
        assertEquals(1.25f, WindowLayout.textScale(LayoutKind.TABLET_PORTRAIT), 0f)
        assertEquals(1f, WindowLayout.textScale(LayoutKind.PHONE_PORTRAIT), 0f)
        assertEquals(1f, WindowLayout.textScale(LayoutKind.PHONE_LANDSCAPE), 0f)
    }

    @Test
    fun tabletHistoryTextIsLargestAndPhoneHistoryUnchanged() {
        // 20 sp expressions and 30 sp results on tablets, from 14 and 20 on phones.
        assertEquals(1.5f, WindowLayout.historyTextScale(LayoutKind.WIDE), 0f)
        assertEquals(1.5f, WindowLayout.historyTextScale(LayoutKind.TABLET_PORTRAIT), 0f)
        assertEquals(1f, WindowLayout.historyTextScale(LayoutKind.PHONE_PORTRAIT), 0f)
        assertEquals(1f, WindowLayout.historyTextScale(LayoutKind.PHONE_LANDSCAPE), 0f)
    }

    @Test
    fun wideHistoryPaneTakesJustOverHalfTheWidth() {
        assertEquals(704, WindowLayout.historyPaneWidthDp(1280))
        assertEquals(462, WindowLayout.historyPaneWidthDp(840))
    }

    @Test
    fun wideKeysFillTheHeightWithinTheirLimits() {
        // A 10-inch tablet on its side: keys stop at the cap rather than growing large.
        assertEquals(88, WindowLayout.wideKeyHeightDp(800))
        // A shorter window: keys fill the height under a normal display box.
        assertEquals(74, WindowLayout.wideKeyHeightDp(600))
        // The shortest wide window still gets touchable keys.
        assertEquals(50, WindowLayout.wideKeyHeightDp(480))
        assertEquals(48, WindowLayout.wideKeyHeightDp(400))
        assertEquals(470, WindowLayout.keypadHeightDp(88))
    }

    @Test
    fun tabletPortraitKeypadHasPhoneSizedKeysInACappedColumn() {
        assertEquals(350, WindowLayout.tabletKeypadHeightDp())
        assertEquals(600, WindowLayout.tabletColumnWidthDp(800))
        assertEquals(600, WindowLayout.tabletColumnWidthDp(673))
        assertEquals(520, WindowLayout.tabletColumnWidthDp(520))
    }
}
