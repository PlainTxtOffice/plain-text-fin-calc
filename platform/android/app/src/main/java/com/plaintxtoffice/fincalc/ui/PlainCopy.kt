package com.plaintxtoffice.fincalc.ui

import android.content.ClipData
import android.content.ClipboardManager
import android.view.ActionMode
import android.view.Menu
import android.view.MenuItem
import android.widget.TextView
import com.plaintxtoffice.fincalc.R

/**
 * Text copied from the display, without the thousands commas, which are for the screen only. Operators and
 * decimals never contain a comma, so removing every comma leaves exactly the plain numbers.
 */
fun plainCopyText(selected: CharSequence): String = selected.toString().replace(",", "")

/** The display's text selection menu: Copy puts plain numbers on the clipboard, and Share is left out. */
internal class PlainCopy(private val view: TextView) : ActionMode.Callback {
    override fun onCreateActionMode(mode: ActionMode, menu: Menu): Boolean = true

    override fun onPrepareActionMode(mode: ActionMode, menu: Menu): Boolean {
        // Share would send the shown text, commas included.
        menu.removeItem(android.R.id.shareText)
        return true
    }

    override fun onActionItemClicked(mode: ActionMode, item: MenuItem): Boolean {
        if (item.itemId != android.R.id.copy) return false
        val start = minOf(view.selectionStart, view.selectionEnd).coerceAtLeast(0)
        val end = maxOf(view.selectionStart, view.selectionEnd).coerceAtLeast(start)
        val selected = if (start == end) view.text else view.text.subSequence(start, end)
        val clipboard = view.context.getSystemService(ClipboardManager::class.java)
        clipboard.setPrimaryClip(ClipData.newPlainText(view.context.getString(R.string.app_name), plainCopyText(selected)))
        mode.finish()
        return true
    }

    override fun onDestroyActionMode(mode: ActionMode) = Unit
}
