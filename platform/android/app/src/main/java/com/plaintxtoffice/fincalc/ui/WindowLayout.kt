package com.plaintxtoffice.fincalc.ui

/**
 * Which arrangement the calculator screen uses, chosen from the window's size in dp, not the device's
 * orientation, so tablets, foldables, and split screen get the layout that fits the space they have.
 */
enum class LayoutKind {
    /** Phone held upright: history above, display and keypad below. */
    PHONE_PORTRAIT,
    /** Phone on its side: history beside the display and keypad. */
    PHONE_LANDSCAPE,
    /** Tablet held upright: phone order, with a taller keypad at a capped width. */
    TABLET_PORTRAIT,
    /** Wide window, such as a tablet on its side: calculator on the left, history panel on the right. */
    WIDE,
}

/** Layout rules for large windows, kept as plain arithmetic so local tests can check them without a device. */
object WindowLayout {
    /** Google's "expanded" width class starts here. */
    const val WIDE_MIN_WIDTH_DP = 840
    /** Google's "medium" width class starts here. */
    const val TABLET_MIN_WIDTH_DP = 600
    /** Windows lower than this are phones on their side, whatever their width. */
    const val SHORT_WINDOW_DP = 480
    /** Width of the history panel in the wide layout. */
    const val HISTORY_PANE_DP = 420
    /** The tablet portrait display and keypad are no wider than this, centered. */
    const val TABLET_COLUMN_MAX_DP = 600
    /** Share of the window height the tablet portrait keypad takes. */
    const val TABLET_KEYPAD_HEIGHT_SHARE = 0.4f
    /** Text on tablet layouts is this much larger than on phones, for reading at arm's length. */
    const val LARGE_TEXT_SCALE = 1.25f

    fun kind(widthDp: Int, heightDp: Int): LayoutKind = when {
        widthDp >= WIDE_MIN_WIDTH_DP && heightDp >= SHORT_WINDOW_DP -> LayoutKind.WIDE
        widthDp >= TABLET_MIN_WIDTH_DP && heightDp >= SHORT_WINDOW_DP -> LayoutKind.TABLET_PORTRAIT
        widthDp > heightDp -> LayoutKind.PHONE_LANDSCAPE
        else -> LayoutKind.PHONE_PORTRAIT
    }

    /**
     * True when the history list starts at the top, oldest first, with new results added underneath: the wide
     * layout's tall side panel read as upside down when it filled from the bottom (the owner's choice). Every
     * other layout keeps the newest result just above the display.
     */
    fun historyFromTop(kind: LayoutKind): Boolean = kind == LayoutKind.WIDE

    /** Multiplier for display, history, and key text sizes. */
    fun textScale(kind: LayoutKind): Float =
        if (kind == LayoutKind.WIDE || kind == LayoutKind.TABLET_PORTRAIT) LARGE_TEXT_SCALE else 1f

    /** Height of the tablet portrait keypad for a window [heightDp] tall. */
    fun tabletKeypadHeightDp(heightDp: Int): Int = (heightDp * TABLET_KEYPAD_HEIGHT_SHARE).toInt()

    /** Width of the tablet portrait display and keypad column in a window [widthDp] wide. */
    fun tabletColumnWidthDp(widthDp: Int): Int = minOf(widthDp, TABLET_COLUMN_MAX_DP)
}
