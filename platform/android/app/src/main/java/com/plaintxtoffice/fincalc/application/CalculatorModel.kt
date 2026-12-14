package com.plaintxtoffice.fincalc.application

import android.app.Application
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.lifecycle.AndroidViewModel
import com.plaintxtoffice.fincalc.adapters.*
import com.plaintxtoffice.fincalc.config.Settings
import com.plaintxtoffice.fincalc.domains.calc.HistoryEntry
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors

/** Immutable UI state, also used to restore unfinished input after process recreation. */
data class ScreenState(
    val stored: StoredState = StoredState(), val expression: String = "", val status: String = "Loading…",
    val tokens: List<String> = emptyList(), val pending: Boolean = false, val ready: Boolean = false,
    /** RPN mode only: the Y register as shown, null when empty; then the stack for saved UI state, X first. */
    val rpnY: String? = null,
    val rpnLevels: List<String> = emptyList(), val rpnEntry: String = "", val rpnLift: Boolean = true,
    val rpnKeys: List<String> = emptyList(),
)

/** Serialize arithmetic and disk operations off the UI thread; survive Activity recreation. */
class CalculatorModel(application: Application) : AndroidViewModel(application) {
    private val queue = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private lateinit var session: CalculatorSession
    var current = ScreenState()
        private set
    var onChange: ((ScreenState) -> Unit)? = null

    init {
        queue.execute {
            val store = StateStore(File(application.filesDir, "calculator.json"))
            var warning = ""
            val stored = try { store.load() } catch (error: Exception) {
                Log.e("PlainTextFinCalc", "Cannot load saved calculator state", error)
                warning = "Could not load saved history and settings. Defaults are in use."
                StoredState()
            }
            session = CalculatorSession(stored, store::save)
            publish(warning)
        }
    }

    private fun publish(message: String? = null) {
        val builder = session.builder
        val rpn = session.rpn
        val snapshot = ScreenState(session.state, session.shownExpression(), message ?: session.status,
            builder.symbols(), builder.hasPendingResult(), true,
            session.shownY(), rpn.levels, rpn.entry.orEmpty(), rpn.lift, rpn.keys)
        main.post { current = snapshot; onChange?.invoke(snapshot) }
    }

    private fun submit(action: () -> Unit) {
        queue.execute {
            try { action(); publish() } catch (error: Exception) {
                if (error is IOException) Log.e("PlainTextFinCalc", "Storage operation failed", error)
                publish(if (error is IOException) "Could not save. Your previous history is unchanged."
                    else error.message ?: "Calculation failed")
            }
        }
    }

    fun press(key: String) = submit { session.press(key) }
    fun reuse(entry: HistoryEntry) = submit { session.reuse(entry) }
    fun setTapeSession(name: String?) = submit { session.setTapeSession(name) }
    fun clearHistory() = submit { session.clearHistory() }
    fun updateSettings(settings: Settings) = submit { session.updateSettings(settings) }
    fun restore(tokens: List<String>, pending: Boolean) = submit { session.restore(tokens, pending) }
    fun restoreRpn(levels: List<String>, entry: String, lift: Boolean, keys: List<String>) =
        submit { session.restoreRpn(levels, entry, lift, keys) }

    /** Export reports its own outcome; the shared save message would wrongly mention history. */
    fun export(uri: Uri, plainText: Boolean = false) = queue.execute {
        try {
            val resolver = getApplication<Application>().contentResolver
            val stream = resolver.openOutputStream(uri, "wt") ?: throw IOException("Cannot open export")
            stream.bufferedWriter(Charsets.UTF_8).use { writer ->
                if (plainText) HistoryExport.writeText(session.state, writer)
                else HistoryExport.write(session.state.history, writer)
            }
            publish("History exported.")
        } catch (error: Exception) {
            Log.e("PlainTextFinCalc", "History export failed", error)
            publish("Could not export history. Choose another location and try again.")
        }
    }

    override fun onCleared() { queue.shutdown() }
}
