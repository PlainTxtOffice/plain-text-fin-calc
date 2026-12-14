package com.plaintxtoffice.fincalc.ui

import android.text.TextPaint
import android.text.TextUtils
import android.util.TypedValue
import android.widget.TextView

/**
 * One-line text that shrinks to fit its width, down to [DisplayFit.fittedTextSp]'s smallest size, where the
 * view cuts it with an ellipsis at [cut]. [fullSp] gives the size the current text would have with room to
 * spare; it is read each time, so callers can change it with the text.
 */
fun TextView.fitOneLine(fullSp: () -> Float, minScale: Float, cut: TextUtils.TruncateAt) {
    isSingleLine = true
    ellipsize = cut
    addOnLayoutChangeListener { _, left, _, right, _, oldLeft, _, oldRight, _ ->
        // The size depends on the width, which is unknown until layout; changing it needs a new pass.
        if (right - left != oldRight - oldLeft) post { refit(fullSp(), minScale) }
    }
}

/** Sets the size at which the text fits one line; call after changing the text. No-op before the first layout. */
fun TextView.refit(fullSp: Float, minScale: Float) {
    val fullPx = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, fullSp, resources.displayMetrics)
    val available = width - paddingLeft - paddingRight
    if (available <= 0) {
        if (fullPx != textSize) setTextSize(TypedValue.COMPLEX_UNIT_PX, fullPx)
        return
    }
    val measure = TextPaint(paint)
    val content = text.toString()
    fun widthAt(px: Float): Float = measure.apply { textSize = px }.measureText(content)
    // Fit in pixels: with a larger system font, sp sizes no longer scale in proportion to each other.
    var fittedPx = DisplayFit.fittedTextSp(widthAt(fullPx), available.toFloat(), fullPx, minScale)
    // Text width is not exactly proportional to size (glyph hinting), so step down until it really fits.
    val minPx = fullPx * minScale
    while (fittedPx > minPx && widthAt(fittedPx) > available) fittedPx = maxOf(minPx, fittedPx - 1f)
    if (fittedPx != textSize) setTextSize(TypedValue.COMPLEX_UNIT_PX, fittedPx)
}
