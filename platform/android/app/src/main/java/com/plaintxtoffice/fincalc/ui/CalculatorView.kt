package com.plaintxtoffice.fincalc.ui

import android.annotation.SuppressLint
import android.content.Context
import android.text.TextPaint
import android.text.TextUtils
import android.util.TypedValue
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.view.ViewCompat
import com.plaintxtoffice.fincalc.R
import com.plaintxtoffice.fincalc.application.ScreenState
import com.plaintxtoffice.fincalc.domains.calc.HistoryEntry

/**
 * Render the calculator in the layout that fits the window (see [WindowLayout.kind]): the phone's vertical or
 * side-by-side layouts, a tablet portrait layout with larger history text above, or a wide layout with the
 * calculator on the left and a history panel, the main pane, on the right.
 */
// Constructed in Kotlin with required callbacks and theme colors; never inflated from XML.
@SuppressLint("ViewConstructor")
class CalculatorView(
    context: Context, private val colors: ThemeColors, inputMode: String, onKey: (String) -> Unit,
    reuse: (HistoryEntry) -> Unit,
) : LinearLayout(context) {
    private val rpn = inputMode == "rpn"
    private val widthDp = resources.configuration.screenWidthDp
    private val heightDp = resources.configuration.screenHeightDp
    private val kind = WindowLayout.kind(widthDp, heightDp)
    private val landscape = kind == LayoutKind.PHONE_LANDSCAPE
    /** Larger text on tablet layouts; 1 on phones. */
    private val scale = WindowLayout.textScale(kind)
    private val ySp = DisplayFit.Y_TEXT_SP * scale
    /** RPN in phone landscape: the Y line shares the algebraic display height so the keys keep theirs. */
    private val compact = DisplayFit.compact(rpn, landscape, heightDp)
    private val tape = TapeView(context, colors, reuse, WindowLayout.historyFromTop(kind), WindowLayout.historyTextScale(kind))
    private val empty = TextView(context).apply {
        setText(R.string.history_empty)
        textSize = 15f; gravity = Gravity.CENTER; setTextColor(colors.muted)
        setPadding(context.dp(24), 0, context.dp(24), 0)
    }
    /**
     * RPN mode only: the Y register value above the main line, which shows X; each line starts with its
     * register name ([registerLabel]). The value never wraps and is empty when the register is. A long
     * value shrinks to fit (see [fitOneLine]) and is cut at the start, with an ellipsis, only below the
     * smallest size.
     */
    private val yRegister = TextView(context).apply {
        textSize = ySp; gravity = Gravity.END or Gravity.CENTER_VERTICAL
        setTextColor(colors.muted); fontFeatureSettings = "tnum"
        minHeight = context.dp(DisplayFit.Y_HEIGHT_DP)
        setPadding(context.dp(12), 0, context.dp(12), 0)
        fitOneLine({ ySp }, DisplayFit.Y_MIN_SCALE, TextUtils.TruncateAt.START)
    }
    /** Size the display text would have with room to spare; it steps down as the text grows. */
    private var displayFullSp = DisplayFit.displayTextSp(1, compact) * scale
    /**
     * The expression being typed, or a result. It stays on one line: a long value shrinks to fit, down to
     * half its size, and only then is cut at the start, so the latest digits stay in view.
     */
    private val display = TextView(context).apply {
        textSize = displayFullSp; gravity = Gravity.END or Gravity.CENTER_VERTICAL
        setTextColor(colors.text); fontFeatureSettings = "tnum"
        minHeight = context.dp(DisplayFit.displayMinHeightDp(compact))
        setPadding(context.dp(12), context.dp(DisplayFit.displayTopPaddingDp(compact)), context.dp(12), 0)
        setTextIsSelectable(true)
        // Copy gives plain numbers, without the thousands commas shown on screen.
        customSelectionActionModeCallback = PlainCopy(this)
        fitOneLine({ displayFullSp }, DisplayFit.LINE_MIN_SCALE, TextUtils.TruncateAt.START)
    }
    private val status = TextView(context).apply {
        textSize = STATUS_TEXT_SP; setTextColor(colors.accent); gravity = Gravity.END
        isSingleLine = true; ellipsize = TextUtils.TruncateAt.END
        accessibilityLiveRegion = ACCESSIBILITY_LIVE_REGION_POLITE
        minHeight = context.dp(STATUS_HEIGHT_DP)
        setPadding(context.dp(12), 0, context.dp(12), context.dp(4))
    }
    init {
        val history = FrameLayout(context).apply {
            background = context.rounded(colors.surface)
            clipToOutline = true
            addView(tape, FrameLayout.LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT))
            addView(empty, FrameLayout.LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT))
        }
        // The display lines (Y and X in RPN mode) and the status line, each a fixed height sized for its largest
        // text, so the keypad stays put as long entries shrink to fit and as hints such as "Mismatched
        // parentheses" come and go.
        val displayHeight = display.fixedLineHeight(displayFullSp, DisplayFit.displayMinHeightDp(compact))
        val readout = LinearLayout(context).apply { orientation = VERTICAL }
        if (rpn) {
            // X is the number an operator works on; Y is the number before it on the stack.
            readout.addView(labelledLine(R.string.rpn_y_label, yRegister, colors.muted, yRegister.fixedLineHeight(ySp, DisplayFit.Y_HEIGHT_DP)),
                LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT))
            readout.addView(labelledLine(R.string.rpn_x_label, display, colors.muted, displayHeight),
                LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT))
        } else {
            readout.addView(display, LayoutParams(LayoutParams.MATCH_PARENT, displayHeight))
        }
        readout.addView(status, LayoutParams(LayoutParams.MATCH_PARENT, status.fixedLineHeight(STATUS_TEXT_SP, STATUS_HEIGHT_DP)))
        val keypad = KeypadView(context, colors, inputMode, onKey, scale)
        val controls = LinearLayout(context).apply { orientation = VERTICAL }
        val matchWrap = { LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT) }
        when (kind) {
            LayoutKind.WIDE -> {
                // The history is the main pane (55% of the width). The calculator beside it has keys that grow
                // to fill the height up to a cap; any height left over goes to the display box, result at its foot.
                orientation = HORIZONTAL
                readout.background = context.rounded(colors.surface)
                readout.gravity = Gravity.BOTTOM
                readout.setPadding(0, context.dp(8), 0, context.dp(4))
                val keyHeight = WindowLayout.wideKeyHeightDp(heightDp)
                controls.addView(readout, LayoutParams(LayoutParams.MATCH_PARENT, 0, 1f))
                controls.addView(keypad, LayoutParams(LayoutParams.MATCH_PARENT, context.dp(WindowLayout.keypadHeightDp(keyHeight)))
                    .apply { topMargin = context.dp(8) })
                addView(controls, LayoutParams(0, LayoutParams.MATCH_PARENT, 1f))
                addView(historyPanel(history), LayoutParams(context.dp(WindowLayout.historyPaneWidthDp(widthDp)), LayoutParams.MATCH_PARENT)
                    .apply { leftMargin = context.dp(12) })
            }
            LayoutKind.PHONE_LANDSCAPE -> {
                orientation = HORIZONTAL
                controls.addView(readout, matchWrap())
                controls.addView(keypad, LayoutParams(LayoutParams.MATCH_PARENT, 0, 1f))
                addView(history, LayoutParams(0, LayoutParams.MATCH_PARENT, 1f))
                addView(controls, LayoutParams(0, LayoutParams.MATCH_PARENT, 1.3f).apply { leftMargin = context.dp(8) })
            }
            LayoutKind.TABLET_PORTRAIT -> {
                // Phone order: the history above takes the spare height, and the display spans the full width
                // like it (the owner's choice); only the keypad sits in a centered column of capped width.
                orientation = VERTICAL
                addView(history, LayoutParams(LayoutParams.MATCH_PARENT, 0, 1f))
                addView(readout, matchWrap())
                addView(keypad, LayoutParams(context.dp(WindowLayout.tabletColumnWidthDp(widthDp)), context.dp(WindowLayout.tabletKeypadHeightDp()))
                    .apply { gravity = Gravity.CENTER_HORIZONTAL })
            }
            LayoutKind.PHONE_PORTRAIT -> {
                orientation = VERTICAL
                controls.addView(readout, matchWrap())
                controls.addView(keypad, LayoutParams(LayoutParams.MATCH_PARENT, context.dp(300)))
                addView(history, LayoutParams(LayoutParams.MATCH_PARENT, 0, 1f))
                addView(controls, matchWrap())
            }
        }
    }

    /** The wide layout's history: a panel with a "History" heading above the list. */
    private fun historyPanel(history: FrameLayout): LinearLayout = LinearLayout(context).apply {
        orientation = VERTICAL
        background = context.rounded(colors.surface)
        clipToOutline = true
        history.background = null
        addView(TextView(context).apply {
            setText(R.string.history_heading)
            textSize = 20f
            typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.NORMAL)
            setTextColor(colors.text)
            setPadding(context.dp(16), context.dp(14), context.dp(16), context.dp(12))
            ViewCompat.setAccessibilityHeading(this, true)
        }, LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT))
        addView(android.view.View(context).apply { setBackgroundColor(withAlpha(colors.muted, 0x30)) },
            LayoutParams(LayoutParams.MATCH_PARENT, context.dp(1)))
        addView(history, LayoutParams(LayoutParams.MATCH_PARENT, 0, 1f))
    }

    fun render(state: ScreenState) {
        val commas = state.stored.settings.numberCommas
        // Commas are added for display only, so their length counts toward the size steps too.
        val expression = shownNumbers(state.expression.ifEmpty { "0" }, commas)
        // Shrink in steps as the expression grows; past the last step it shrinks to fit the line.
        displayFullSp = DisplayFit.displayTextSp(expression.length, compact) * scale
        display.text = KeyLabels.format(expression)
        display.refit(displayFullSp, DisplayFit.LINE_MIN_SCALE)
        if (rpn) {
            display.contentDescription = context.getString(R.string.rpn_x_description, display.text)
            val y = state.rpnY?.let { KeyLabels.format(shownNumbers(it, commas)) }
            yRegister.text = y.orEmpty()
            yRegister.contentDescription = if (y == null) context.getString(R.string.rpn_y_description_empty)
                else context.getString(R.string.rpn_y_description, y)
            yRegister.refit(ySp, DisplayFit.Y_MIN_SCALE)
        }
        status.text = state.status
        val entries = state.stored.tapeEntries
        empty.visibility = if (entries.isEmpty()) VISIBLE else GONE
        tape.showHistory(entries, state.stored.settings.decimalPlaces, commas)
    }

    /** Height in pixels of a one-line box for this view's text at up to [largestSp] (see [DisplayFit.lineBoxHeightPx]). */
    private fun TextView.fixedLineHeight(largestSp: Float, minHeightDp: Int): Int {
        val largestPx = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, largestSp, resources.displayMetrics)
        val metrics = TextPaint(paint).apply { textSize = largestPx }.fontMetricsInt
        return DisplayFit.lineBoxHeightPx(context.dp(minHeightDp), metrics.bottom - metrics.top, paddingTop + paddingBottom)
    }

    /** A register name, X or Y, at the start of an RPN display line, with [value] filling the rest at [valueHeight] px. */
    private fun labelledLine(nameId: Int, value: TextView, labelColor: Int, valueHeight: Int): LinearLayout = LinearLayout(context).apply {
        orientation = HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        addView(TextView(context).apply {
            setText(nameId)
            textSize = 15f
            setTypeface(typeface, android.graphics.Typeface.BOLD)
            setTextColor(labelColor)
            setPadding(context.dp(12), 0, 0, 0)
            // The value's description already names the register.
            importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_NO
        }, LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.WRAP_CONTENT))
        addView(value, LayoutParams(0, valueHeight, 1f))
    }

    private companion object {
        const val STATUS_TEXT_SP = 14f
        const val STATUS_HEIGHT_DP = 24
    }
}
