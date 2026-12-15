package com.plaintxtoffice.fincalc

import com.plaintxtoffice.fincalc.adapters.HistoryExport
import com.plaintxtoffice.fincalc.adapters.StateCodec
import com.plaintxtoffice.fincalc.adapters.StoredState
import com.plaintxtoffice.fincalc.application.CalculatorSession
import com.plaintxtoffice.fincalc.config.Settings
import com.plaintxtoffice.fincalc.domains.calc.HistoryEntry
import com.plaintxtoffice.fincalc.domains.calc.formatResult
import com.plaintxtoffice.fincalc.domains.calc.groupDigits
import com.plaintxtoffice.fincalc.ui.KeyLabels
import com.plaintxtoffice.fincalc.ui.plainCopyText
import com.plaintxtoffice.fincalc.ui.shownNumbers
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.StringWriter
import java.time.Instant

class NumberCommasTest {
    @Test
    fun groupsTheIntegerPartEveryThreeDigits() {
        assertEquals("999", groupDigits("999"))
        assertEquals("1,000", groupDigits("1000"))
        assertEquals("-1,234,567.8901", groupDigits("-1234567.8901"))
        assertEquals("1,234.", groupDigits("1234."))
        assertEquals("0.12345", groupDigits("0.12345"))
        assertEquals(".12345", groupDigits(".12345"))
        assertEquals("1E+30", groupDigits("1E+30"))
        assertEquals("1.2345E+1000", groupDigits("1.2345E+1000"))
    }

    @Test
    fun groupsEachNumberInAnExpressionAndLeavesOperatorsAlone() {
        assertEquals("2,500 * ( 1 + 0.045 ) ^ 10", groupDigits("2500 * ( 1 + 0.045 ) ^ 10"))
        assertEquals("1,234,567 - -5,000 / 1E+30", groupDigits("1234567 - -5000 / 1E+30"))
    }

    @Test
    fun groupingFollowsDecimalPlacesRounding() {
        assertEquals("1,234,567.89", groupDigits(formatResult("1234567.885", 2)))
    }

    @Test
    fun typingDigitByDigitGroupsAndBackspaceRemovesADigit() {
        val session = CalculatorSession(StoredState()) {}
        val shown = mutableListOf<String>()
        "1234567".forEach { session.press(it.toString()); shown += groupDigits(session.shownExpression()) }
        assertEquals(listOf("1", "12", "123", "1,234", "12,345", "123,456", "1,234,567"), shown)
        session.press(".")
        assertEquals("1,234,567.", groupDigits(session.shownExpression()))
        session.press("backspace")
        session.press("backspace")
        assertEquals("123,456", groupDigits(session.shownExpression()))
        // The tokens the evaluator reads stay plain.
        assertEquals(listOf("123456"), session.builder.symbols())
    }

    @Test
    fun rpnEntryAndLevelsGroupForDisplayOnly() {
        val session = CalculatorSession(StoredState(settings = Settings(inputMode = "rpn"))) {}
        "12345".forEach { session.press(it.toString()) }
        assertEquals("12,345", groupDigits(session.shownExpression()))
        session.press("=")
        "1000".forEach { session.press(it.toString()) }
        assertEquals("12,345", groupDigits(session.shownY()!!))
        session.press("*")
        assertEquals("12,345,000", groupDigits(session.shownExpression()))
        assertEquals("12345000", session.state.history.last().result)
    }

    @Test
    fun settingIsOnByDefaultAndCanBeTurnedOff() {
        assertTrue(Settings().numberCommas)
        assertEquals("1,234 + 5", shownNumbers("1234 + 5", commas = true))
        assertEquals("1234 + 5", shownNumbers("1234 + 5", commas = false))
    }

    @Test
    fun savedSettingsWithoutTheKeyReadAsOnAndOffIsKept() {
        assertTrue(StateCodec.decode("""{"settings":{"format":2,"theme":"dark"}}""").settings.numberCommas)
        assertTrue(StateCodec.decode("""{"settings":{"decimal_places":2}}""").settings.numberCommas)
        val off = StoredState(settings = Settings(numberCommas = false))
        assertFalse(StateCodec.decode(StateCodec.encode(off)).settings.numberCommas)
        assertTrue(StateCodec.encode(StoredState()).contains(""""number_commas":true"""))
    }

    @Test
    fun exportsKeepPlainNumbers() {
        val entry = HistoryEntry("1234567 + 1", "1234568", Instant.parse("2026-12-14T12:00:00Z"))
        val state = StoredState(listOf(entry), Settings(numberCommas = true))
        val text = StringWriter().also { HistoryExport.writeText(state, it) }.toString()
        val csv = StringWriter().also { HistoryExport.write(listOf(entry), it) }.toString()
        assertEquals("1234567 + 1 = 1234568\n", text)
        assertTrue(csv.contains("1234567 + 1,1234568"))
        assertFalse(csv.contains("1,234"))
    }

    @Test
    fun copyingFromTheDisplayGivesPlainNumbers() {
        val shown = KeyLabels.format(shownNumbers("2500 * 1234567.89 - 1000", commas = true))
        assertEquals("2,500 × 1,234,567.89 − 1,000", shown)
        assertEquals("2500 × 1234567.89 − 1000", plainCopyText(shown))
        assertEquals("1234567.89", plainCopyText(shown.substring(8, 20)))
        assertEquals("1E+30", plainCopyText("1E+30"))
    }
}
