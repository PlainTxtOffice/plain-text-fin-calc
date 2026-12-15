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
    /** Tablet held upright: phone order, with a full-width display and the keypad in a centered column of capped width. */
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
    /** In the wide layout the history is the main pane: this share of the window width (the owner's choice, B3). */
    const val HISTORY_PANE_SHARE = 0.55f
    /** The tablet portrait keypad is no wider than this, centered; the display above it spans the window. */
    const val TABLET_COLUMN_MAX_DP = 600
    /** Rows of keys on the keypad. */
    const val KEY_ROWS = 5
    /** Space around each key: 3 dp on every side (see [KeypadView]). */
    const val KEY_MARGIN_DP = 6
    /** Wide-layout keys grow to fill the side, but never past this: larger keys looked too big. */
    const val KEY_HEIGHT_MAX_DP = 88
    /** Smallest comfortable touch target. */
    const val KEY_HEIGHT_MIN_DP = 48
    /** Key height in the tablet portrait layout, where the history takes the spare height. */
    const val TABLET_PORTRAIT_KEY_HEIGHT_DP = 64
    /** Height the wide layout keeps for the top bar and a normal-height display box above the keys. */
    const val WIDE_RESERVED_DP = 200
    /** Text on tablet layouts is this much larger than on phones, for reading at arm's length. */
    const val LARGE_TEXT_SCALE = 1.25f
    /** History text on tablets: 20 sp expressions and 30 sp results, so the history reads as the main pane. */
    const val LARGE_HISTORY_TEXT_SCALE = 1.5f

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

    /** Multiplier for history expression and result text sizes. */
    fun historyTextScale(kind: LayoutKind): Float =
        if (kind == LayoutKind.WIDE || kind == LayoutKind.TABLET_PORTRAIT) LARGE_HISTORY_TEXT_SCALE else 1f

    /** Width of the wide layout's history panel in a window [widthDp] wide. */
    fun historyPaneWidthDp(widthDp: Int): Int = (widthDp * HISTORY_PANE_SHARE).toInt()

    /**
     * Key height in the wide layout for a window [heightDp] tall: the keys fill the height left under a
     * normal-height display box, between [KEY_HEIGHT_MIN_DP] and [KEY_HEIGHT_MAX_DP].
     */
    fun wideKeyHeightDp(heightDp: Int): Int =
        ((heightDp - WIDE_RESERVED_DP) / KEY_ROWS - KEY_MARGIN_DP).coerceIn(KEY_HEIGHT_MIN_DP, KEY_HEIGHT_MAX_DP)

    /** Height of a keypad whose keys are [keyHeightDp] tall, with the space around them. */
    fun keypadHeightDp(keyHeightDp: Int): Int = KEY_ROWS * (keyHeightDp + KEY_MARGIN_DP)

    /** Height of the tablet portrait keypad. */
    fun tabletKeypadHeightDp(): Int = keypadHeightDp(TABLET_PORTRAIT_KEY_HEIGHT_DP)

    /** Width of the tablet portrait keypad column in a window [widthDp] wide. */
    fun tabletColumnWidthDp(widthDp: Int): Int = minOf(widthDp, TABLET_COLUMN_MAX_DP)
}
