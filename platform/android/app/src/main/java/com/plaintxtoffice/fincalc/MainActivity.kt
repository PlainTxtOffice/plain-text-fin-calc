package com.plaintxtoffice.fincalc

import android.app.AlertDialog
import androidx.core.widget.doAfterTextChanged
import android.os.Bundle
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.widget.*
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.lifecycle.ViewModelProvider
import com.plaintxtoffice.fincalc.application.CalculatorModel
import com.plaintxtoffice.fincalc.application.ScreenState
import com.plaintxtoffice.fincalc.ui.*

/** Android lifecycle and document-picker boundary; calculations live in the domain. */
class MainActivity : ComponentActivity() {
    private lateinit var tapeTitle: TextView
    private val exportText = registerForActivityResult(ActivityResultContracts.CreateDocument("text/plain")) { uri ->
        if (uri != null) model.export(uri, plainText = true)
    }
    private lateinit var model: CalculatorModel
    private lateinit var calculator: CalculatorView
    private var shownTheme: String? = null
    private var shownMode: String? = null
    private var settingsScreen: SettingsScreen? = null
    private val export = registerForActivityResult(ActivityResultContracts.CreateDocument("text/csv")) { uri ->
        if (uri != null) model.export(uri)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        model = ViewModelProvider(this)[CalculatorModel::class.java]
        if (savedInstanceState != null && !model.current.ready) {
            model.restore(savedInstanceState.getStringArrayList("tokens") ?: emptyList(),
                savedInstanceState.getBoolean("pending"))
            model.restoreRpn(savedInstanceState.getStringArrayList("rpn_levels") ?: emptyList(),
                savedInstanceState.getString("rpn_entry").orEmpty(), savedInstanceState.getBoolean("rpn_lift", true),
                savedInstanceState.getStringArrayList("rpn_keys") ?: emptyList())
        }
        render(model.current)
    }

    override fun onStart() {
        super.onStart()
        model.onChange = ::render
        render(model.current)
    }
    override fun onStop() { model.onChange = null; super.onStop() }
    override fun onSaveInstanceState(outState: Bundle) {
        outState.putStringArrayList("tokens", ArrayList(model.current.tokens))
        outState.putBoolean("pending", model.current.pending)
        outState.putStringArrayList("rpn_levels", ArrayList(model.current.rpnLevels))
        outState.putString("rpn_entry", model.current.rpnEntry)
        outState.putBoolean("rpn_lift", model.current.rpnLift)
        outState.putStringArrayList("rpn_keys", ArrayList(model.current.rpnKeys))
        super.onSaveInstanceState(outState)
    }

    private fun render(state: ScreenState) {
        val settings = state.stored.settings
        // The keypad and display differ by input mode, so a mode change rebuilds the views like a theme change.
        // System appearance follows the device; a device change restarts the activity, which renders again.
        val palette = resolvedTheme(settings.theme, deviceIsDark())
        val paletteChanged = shownTheme != null && shownTheme != palette
        if (shownTheme != palette || shownMode != settings.inputMode) buildViews(palette, settings.inputMode)
        // An open Settings dialog keeps its old colours, so reopen it in the new appearance at the same place.
        val open = settingsScreen
        if (paletteChanged && open != null && open.dialog.isShowing) {
            val position = open.scroll.scrollY
            open.dialog.dismiss()
            openSettings(position)
        }
        tapeTitle.text = state.stored.activeSession?.name ?: getString(R.string.app_name)
        calculator.render(state)
    }

    private fun buildViews(theme: String, inputMode: String) {
        shownTheme = theme
        shownMode = inputMode
        val colors = ThemeColors.forName(this, theme)
        val root = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setBackgroundColor(colors.background) }
        val bar = LinearLayout(this).apply { gravity = Gravity.CENTER_VERTICAL }
        fun barButton(icon: Int, label: Int, onClick: (ImageButton) -> Unit) = ImageButton(this).apply {
            setImageResource(icon)
            imageTintList = android.content.res.ColorStateList.valueOf(colors.text)
            contentDescription = getString(label)
            tooltipText = getString(label)
            background = pressable(colors.surface, colors.text)
            setOnClickListener { onClick(this) }
        }
        // No Send Feedback button here: for this calculator it lives only in Settings and About (owner's choice).
        bar.addView(barButton(R.drawable.ic_history, R.string.history_button) { showHistoryMenu(it) },
            LinearLayout.LayoutParams(dp(48), dp(48)).apply { rightMargin = dp(12) })
        tapeTitle = TextView(this).apply {
            textSize = 22f
            setTextColor(colors.text)
            gravity = Gravity.CENTER_VERTICAL
            isSingleLine = true
            ellipsize = android.text.TextUtils.TruncateAt.END
        }
        bar.addView(tapeTitle,
            LinearLayout.LayoutParams(0, dp(48), 1f))
        bar.addView(barButton(R.drawable.ic_settings, R.string.settings_button) { openSettings() },
            LinearLayout.LayoutParams(dp(48), dp(48)))
        root.addView(bar)
        calculator = CalculatorView(this, colors, inputMode, model::press, model::reuse)
        root.addView(calculator, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f))
        ViewCompat.setOnApplyWindowInsetsListener(root) { view, insets ->
            val bars = insets.getInsets(WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout())
            view.setPadding(bars.left + dp(12), bars.top + dp(8), bars.right + dp(12), bars.bottom + dp(8))
            insets
        }
        setContentView(root)
        WindowCompat.getInsetsController(window, root).apply {
            isAppearanceLightStatusBars = theme == "light"
            isAppearanceLightNavigationBars = theme == "light"
        }
    }

    private fun promptSessionName(context: ContextThemeWrapper) {
        val input = EditText(context).apply {
            setSingleLine()
            hint = getString(R.string.session_name)
        }
        val dialog = AlertDialog.Builder(context).setTitle(R.string.start_session_confirm)
            .setView(input).setNegativeButton(android.R.string.cancel, null)
            .setPositiveButton(R.string.start_session_confirm) { _, _ -> model.setTapeSession(input.text.toString()) }
            .show()
        val start = dialog.getButton(AlertDialog.BUTTON_POSITIVE)
        start.isEnabled = false
        input.doAfterTextChanged { start.isEnabled = !it.isNullOrBlank() }
    }

    private fun dialogContext() = ContextThemeWrapper(this, dialogTheme(shownTheme))
    private val build: Long get() = BuildConfig.VERSION_CODE.toLong()

    private fun openSettings(scrollTo: Int = 0) {
        if (!model.current.ready) return
        val context = dialogContext()
        settingsScreen = showSettings(context, model.current.stored.settings, model::updateSettings,
            openFeedback = { context.sendFeedback(BuildConfig.VERSION_NAME, build) },
            openAbout = { context.showAbout(BuildConfig.VERSION_NAME, build) },
            scrollTo = scrollTo)
    }

    /** Sessions, exports, and clearing the tape. */
    private fun showHistoryMenu(anchor: ImageButton) {
        if (!model.current.ready) return
        val context = dialogContext()
        PopupMenu(context, anchor).apply {
            menu.add(R.string.start_session).setOnMenuItemClickListener { promptSessionName(context); true }
            if (model.current.stored.activeSession != null) {
                menu.add(R.string.end_session).setOnMenuItemClickListener { model.setTapeSession(null); true }
            }
            menu.add(R.string.export_text).setOnMenuItemClickListener { exportText.launch("plain-text-fin-calc-history.txt"); true }
            menu.add("Export CSV").setOnMenuItemClickListener { export.launch("plain-text-fin-calc-history.csv"); true }
            menu.add("Clear History").setOnMenuItemClickListener {
                AlertDialog.Builder(context).setTitle("Clear History?")
                    .setMessage("Remove all saved calculations from this device?")
                    .setNegativeButton("Cancel", null)
                    .setPositiveButton("Clear") { _, _ -> model.clearHistory() }.show()
                true
            }
            show()
        }
    }
}
