package com.plaintxtoffice.fincalc.ui

import org.junit.Assert.*
import org.junit.Test

class DisplayFitTest {
    private fun fitted(width: Float, available: Float) =
        DisplayFit.fittedTextSp(width, available, DisplayFit.Y_TEXT_SP, DisplayFit.Y_MIN_SCALE)

    @Test fun yLineKeepsFullSizeWhenTheTextFits() {
        assertEquals(16f, fitted(100f, 272f), 0f)
        assertEquals(16f, fitted(272f, 272f), 0f)
    }

    /** "Y: 0.3333333333333333333333333333" is about 283dp wide at 16sp; a 320dp screen leaves 272dp. */
    @Test fun yLineShrinksUntilAFullPrecisionValueFits() {
        val size = fitted(283f, 272f)
        assertTrue(size < 16f)
        assertTrue(size > 15f)
        // Text width is proportional to its size.
        assertTrue(283f * size / 16f <= 272f)
    }

    @Test fun yLineFitsAtEveryWidthAboveTheSmallestSize() {
        for (width in 273..680) {
            val size = fitted(width.toFloat(), 272f)
            assertTrue("width $width", width * size / 16f <= 272f)
        }
    }

    @Test fun yLineStopsShrinkingAtTheSmallestSize() {
        assertEquals(6.4f, fitted(2000f, 272f), 0.001f)
        assertEquals(6.4f, fitted(100f, 0.5f), 0.001f)
    }

    /**
     * Digits in the system font with tabular figures are about 0.56 em wide. A 360dp phone leaves about 296dp
     * for a tape result and 312dp for the main display.
     */
    private val digitEm = 0.56f

    @Test fun shortTapeResultsKeepTheirFullSize() {
        val width = "= 1,234.56".length * DisplayFit.TAPE_RESULT_SP * digitEm
        assertEquals(DisplayFit.TAPE_RESULT_SP,
            DisplayFit.fittedTextSp(width, 296f, DisplayFit.TAPE_RESULT_SP, DisplayFit.LINE_MIN_SCALE), 0f)
    }

    /** "= -1234.567890123456789012345678": a 28-digit result with sign and point, the longest the engine gives. */
    @Test fun longestTapeResultFitsANarrowPhoneAboveHalfSize() {
        val width = "= -1234.567890123456789012345678".length * DisplayFit.TAPE_RESULT_SP * digitEm
        val size = DisplayFit.fittedTextSp(width, 296f, DisplayFit.TAPE_RESULT_SP, DisplayFit.LINE_MIN_SCALE)
        assertTrue(size < DisplayFit.TAPE_RESULT_SP)
        assertTrue(size > DisplayFit.TAPE_RESULT_SP * DisplayFit.LINE_MIN_SCALE)
        assertTrue(width * size / DisplayFit.TAPE_RESULT_SP <= 296f)
    }

    /** 2500 × (1 + 0.045) ^ 10 gives a 31-character result, which wrapped on a 360dp phone before fitting. */
    @Test fun longDisplayResultFitsANarrowPhoneAboveHalfSize() {
        val text = "3882.423554332242811582055665"
        val fullSp = DisplayFit.displayTextSp(text.length, compact = false)
        val size = DisplayFit.fittedTextSp(text.length * fullSp * digitEm, 312f, fullSp, DisplayFit.LINE_MIN_SCALE)
        assertTrue(size < fullSp)
        assertTrue(size > fullSp * DisplayFit.LINE_MIN_SCALE)
    }

    @Test fun lineStopsShrinkingAtHalfSize() {
        assertEquals(10f, DisplayFit.fittedTextSp(5000f, 296f, DisplayFit.TAPE_RESULT_SP, DisplayFit.LINE_MIN_SCALE), 0.001f)
    }

    @Test fun onlyRpnInAShortLandscapeWindowIsCompact() {
        assertTrue(DisplayFit.compact(rpn = true, landscape = true, screenHeightDp = 336))
        assertTrue(DisplayFit.compact(rpn = true, landscape = true, screenHeightDp = 411))
        assertFalse(DisplayFit.compact(rpn = false, landscape = true, screenHeightDp = 336))
        assertFalse(DisplayFit.compact(rpn = true, landscape = false, screenHeightDp = 336))
        assertFalse(DisplayFit.compact(rpn = true, landscape = true, screenHeightDp = 800))
    }

    /** The keypad gets the height that is left, so the lines above it must not grow in phone landscape. */
    @Test fun compactYLineAndDisplayTakeTheAlgebraicDisplayHeight() {
        assertEquals(72, DisplayFit.displayMinHeightDp(compact = false))
        assertEquals(DisplayFit.displayMinHeightDp(compact = false),
            DisplayFit.Y_HEIGHT_DP + DisplayFit.displayMinHeightDp(compact = true))
    }

    /** A line of text with font padding is about 1.33 times its size high in the system font. */
    @Test fun compactDisplayTextFitsItsMinimumHeight() {
        val lineHeightPerSp = 1.33f
        for (length in 0..40) {
            val height = DisplayFit.displayTextSp(length, compact = true) * lineHeightPerSp +
                DisplayFit.displayTopPaddingDp(compact = true)
            assertTrue("length $length", height <= DisplayFit.displayMinHeightDp(compact = true))
        }
        assertTrue(DisplayFit.Y_TEXT_SP * lineHeightPerSp <= DisplayFit.Y_HEIGHT_DP)
    }

    @Test fun displayTextSizesOutsideCompactLayoutsAreUnchanged() {
        assertEquals(44f, DisplayFit.displayTextSp(10, compact = false), 0f)
        assertEquals(34f, DisplayFit.displayTextSp(16, compact = false), 0f)
        assertEquals(26f, DisplayFit.displayTextSp(24, compact = false), 0f)
        assertEquals(22f, DisplayFit.displayTextSp(25, compact = false), 0f)
        assertEquals(8, DisplayFit.displayTopPaddingDp(compact = false))
        assertEquals(34f, DisplayFit.displayTextSp(1, compact = true), 0f)
        assertEquals(22f, DisplayFit.displayTextSp(25, compact = true), 0f)
    }

    /** The display box is sized once for its first, largest text; no longer entry may need a taller line. */
    @Test fun shortestEntryHasTheLargestDisplayText() {
        for (compact in listOf(false, true)) {
            val first = DisplayFit.displayTextSp(1, compact)
            for (length in 1..400) assertTrue("length $length", DisplayFit.displayTextSp(length, compact) <= first)
        }
    }

    @Test fun lineBoxKeepsItsMinimumWhenTheTextFits() {
        assertEquals(189, DisplayFit.lineBoxHeightPx(189, 150, 21))
    }

    @Test fun lineBoxGrowsToHoldItsLargestLine() {
        // A larger system font: a 44sp line at 1.3 times is taller than the 72dp minimum.
        assertEquals(240, DisplayFit.lineBoxHeightPx(189, 219, 21))
    }

    @Test fun lineBoxHeightDoesNotDependOnTheCurrentText() {
        val heights = (1..60).map { length ->
            DisplayFit.lineBoxHeightPx(189, (DisplayFit.displayTextSp(1, false) * 3.4f).toInt(), 21)
                .also { assertTrue(DisplayFit.displayTextSp(length, false) <= DisplayFit.displayTextSp(1, false)) }
        }
        assertEquals(1, heights.toSet().size)
    }
}
