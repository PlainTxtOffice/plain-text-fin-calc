package com.plaintxtoffice.fincalc.ui

import android.app.AlertDialog
import android.content.Context
import android.text.InputType
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.widget.*
import com.plaintxtoffice.fincalc.R
import com.plaintxtoffice.fincalc.config.Settings
import com.plaintxtoffice.fincalc.domains.calc.DecimalMath
import java.util.Locale

/** The cap Settings saves: null when unlimited, otherwise the typed number kept within 1 to 10,000, or [current] when blank. */
fun historyCap(typed: String, unlimited: Boolean, current: Int?): Int? {
    if (unlimited) return null
    val requested = typed.trim().toIntOrNull() ?: return current ?: 1000
    return requested.coerceIn(1, 10000)
}

/**
 * Whether choices whose natural widths are [choiceWidths] fit side by side in [availableWidth]. When they
 * do not, as with very large text on a narrow phone, the Appearance choices stack instead of breaking a
 * word such as "System" across two lines.
 */
fun choicesFitInOneRow(choiceWidths: List<Int>, availableWidth: Int): Boolean = choiceWidths.sum() <= availableWidth

/** The Appearance choices: one row of three, stacked only when the text is too large to fit across. */
private class AppearanceChoices(context: Context) : RadioGroup(context) {
    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val oneRow = MeasureSpec.getMode(widthMeasureSpec) == MeasureSpec.UNSPECIFIED || run {
            val natural = MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED)
            val widths = (0 until childCount).map { index ->
                getChildAt(index).run { measure(natural, natural); measuredWidth }
            }
            choicesFitInOneRow(widths, MeasureSpec.getSize(widthMeasureSpec) - paddingLeft - paddingRight)
        }
        orientation = if (oneRow) HORIZONTAL else VERTICAL
        for (index in 0 until childCount) {
            (getChildAt(index).layoutParams as LinearLayout.LayoutParams).apply {
                width = if (oneRow) LayoutParams.WRAP_CONTENT else LayoutParams.MATCH_PARENT
                weight = if (oneRow) 1f else 0f
            }
        }
        super.onMeasure(widthMeasureSpec, heightMeasureSpec)
    }
}

/** An open Settings dialog and its scrolling form, so the activity can reopen it at the same place. */
class SettingsScreen(val dialog: AlertDialog, val scroll: ScrollView)

/**
 * Edit presentation preferences, the input mode, and the history retention cap. Each change applies at
 * once; the history cap applies when Settings closes, so typing a number never trims history part way
 * through. The last rows open Send Feedback and About. [scrollTo] restores the scroll position when the
 * activity reopens Settings after an appearance change.
 */
fun showSettings(
    context: Context,
    settings: Settings,
    save: (Settings) -> Unit,
    openFeedback: () -> Unit,
    openAbout: () -> Unit,
    scrollTo: Int = 0,
): SettingsScreen {
    val form = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        setPadding(context.dp(20), context.dp(8), context.dp(20), 0)
    }
    var current = settings
    fun apply(updated: Settings) {
        if (updated != current) { current = updated; save(updated) }
    }
    fun note(textId: Int) = TextView(context).apply {
        setText(textId)
        setPadding(0, context.dp(4), 0, context.dp(16))
    }
    fun choices(label: String, options: List<String>, selection: Int, chosen: (Int) -> Unit): Spinner {
        form.addView(TextView(context).apply { text = label })
        return Spinner(context).apply {
            adapter = ArrayAdapter(context, android.R.layout.simple_spinner_dropdown_item, options)
            contentDescription = label
            setSelection(selection, false)
            onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
                override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) = chosen(position)
                override fun onNothingSelected(parent: AdapterView<*>?) = Unit
            }
            form.addView(this)
        }
    }
    form.addView(TextView(context).apply {
        text = context.resources.getQuantityString(
            R.plurals.settings_precision,
            DecimalMath.context.precision, DecimalMath.context.precision,
        )
    })
    form.addView(note(R.string.settings_precision_explanation))
    choices(context.getString(R.string.settings_decimal_places),
        listOf(context.getString(R.string.settings_all_digits)) + (0..6).map { it.toString() },
        settings.decimalPlaces?.plus(1) ?: 0) { position ->
        apply(current.copy(decimalPlaces = if (position == 0) null else position - 1))
    }
    form.addView(note(R.string.settings_rounding_explanation))
    form.addView(Switch(context).apply {
        setText(R.string.settings_number_commas)
        isChecked = settings.numberCommas
        setOnCheckedChangeListener { _, checked -> apply(current.copy(numberCommas = checked)) }
    })
    form.addView(note(R.string.settings_number_commas_explanation))
    choices(context.getString(R.string.settings_input_mode),
        listOf(context.getString(R.string.settings_input_mode_algebraic), context.getString(R.string.settings_input_mode_rpn)),
        if (settings.inputMode == "rpn") 1 else 0) { position ->
        apply(current.copy(inputMode = if (position == 1) "rpn" else "algebraic"))
    }
    form.addView(note(R.string.settings_input_mode_explanation))

    // Appearance: one row of three choices, never a dropdown.
    form.addView(TextView(context).apply { setText(R.string.settings_appearance) })
    val appearance = AppearanceChoices(context).apply {
        contentDescription = context.getString(R.string.settings_appearance)
        setPadding(0, 0, 0, context.dp(16))
    }
    APPEARANCES.forEachIndexed { index, (name, title) ->
        appearance.addView(RadioButton(context).apply {
            id = View.generateViewId()
            text = title
            tag = name
            isChecked = settings.theme == name
        }, RadioGroup.LayoutParams(RadioGroup.LayoutParams.WRAP_CONTENT, RadioGroup.LayoutParams.WRAP_CONTENT, 1f))
    }
    form.addView(appearance)

    val unlimited = Switch(context).apply { setText(R.string.settings_unlimited_history); isChecked = settings.maxHistoryEntries == null }
    form.addView(unlimited)
    form.addView(TextView(context).apply { setText(R.string.settings_history_limit) })
    val cap = EditText(context).apply {
        inputType = InputType.TYPE_CLASS_NUMBER
        contentDescription = context.getString(R.string.settings_history_limit_description)
        // Match the integer parser with ungrouped digits in the editable field.
        setText(String.format(Locale.ROOT, "%d", settings.maxHistoryEntries ?: 1000))
        isEnabled = !unlimited.isChecked
    }
    form.addView(cap)
    unlimited.setOnCheckedChangeListener { _, checked -> cap.isEnabled = !checked }
    fun typedCap() = historyCap(cap.text.toString(), unlimited.isChecked, current.maxHistoryEntries)
    appearance.setOnCheckedChangeListener { group, checkedId ->
        val name = group.findViewById<RadioButton>(checkedId)?.tag as? String ?: return@setOnCheckedChangeListener
        // Settings reopens in the new appearance, so the typed history limit is saved with it.
        apply(current.copy(theme = name, maxHistoryEntries = typedCap()))
    }
    form.addView(note(R.string.settings_history_limit_explanation))

    val scroll = ScrollView(context).apply { addView(form) }
    val dialog = AlertDialog.Builder(context).setTitle(R.string.settings_title)
        .setView(scroll)
        .setPositiveButton(R.string.action_done, null).create()
    fun row(title: String, open: () -> Unit) = TextView(context).apply {
        text = title
        textSize = 17f
        setTextColor(context.primaryTextColor())
        minHeight = context.dp(48)
        gravity = Gravity.CENTER_VERTICAL
        val ripple = TypedValue()
        context.theme.resolveAttribute(android.R.attr.selectableItemBackground, ripple, true)
        setBackgroundResource(ripple.resourceId)
        setOnClickListener { open() }
    }
    form.addView(row(context.getString(R.string.send_feedback), openFeedback))
    form.addView(row(context.getString(R.string.about), openAbout))
    // Done, Back, or a tap outside: the history cap applies as Settings closes.
    dialog.setOnDismissListener { apply(current.copy(maxHistoryEntries = typedCap())) }
    dialog.show()
    if (scrollTo > 0) scroll.post { scroll.scrollTo(0, scrollTo) }
    return SettingsScreen(dialog, scroll)
}
