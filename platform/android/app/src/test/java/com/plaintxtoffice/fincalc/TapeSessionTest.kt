package com.plaintxtoffice.fincalc

import com.plaintxtoffice.fincalc.adapters.*
import com.plaintxtoffice.fincalc.application.CalculatorSession
import java.io.StringWriter
import org.junit.Assert.assertEquals
import org.junit.Test

class TapeSessionTest {
    @Test fun repeatedNamesKeepSeparateTapesAfterRestart() {
        var saved = StoredState()
        val session = CalculatorSession(saved) { saved = it }
        session.press("1"); session.press("=")
        session.setTapeSession("Estimate")
        session.press("2"); session.press("=")
        session.setTapeSession(" Estimate ")
        session.press("3"); session.press("=")
        val loaded = StateCodec.decode(StateCodec.encode(saved))
        val text = StringWriter()
        HistoryExport.writeText(loaded, text)
        assertEquals("Estimate\n\n3 = 3\n", text.toString())
        assertEquals(3, loaded.history.size)
        session.setTapeSession(null)
        assertEquals(3, saved.tapeEntries.size)
    }
}
