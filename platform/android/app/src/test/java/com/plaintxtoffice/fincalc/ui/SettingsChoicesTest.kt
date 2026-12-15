package com.plaintxtoffice.fincalc.ui

import com.plaintxtoffice.fincalc.adapters.StateCodec
import com.plaintxtoffice.fincalc.config.Settings
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class SettingsChoicesTest {
    @Test
    fun appearanceChoicesAreSystemLightDarkWithSystemTheDefault() {
        assertEquals(listOf("System", "Light", "Dark"), APPEARANCES.map { it.second })
        assertEquals("system", Settings().theme)
    }

    @Test
    fun appearanceChoicesStayInOneRowWhenTheyFit() {
        assertTrue(choicesFitInOneRow(listOf(200, 160, 160), 600))
        assertTrue(choicesFitInOneRow(listOf(200, 200, 200), 600))
    }

    @Test
    fun appearanceChoicesStackWhenLargeTextCannotFit() {
        assertFalse(choicesFitInOneRow(listOf(330, 270, 260), 792))
    }

    @Test
    fun systemAppearanceFollowsTheDevice() {
        assertEquals("dark", resolvedTheme("system", deviceIsDark = true))
        assertEquals("light", resolvedTheme("system", deviceIsDark = false))
        assertEquals("light", resolvedTheme("light", deviceIsDark = true))
        assertEquals("dark", resolvedTheme("dark", deviceIsDark = false))
    }

    @Test
    fun savedAppearanceIsReadBackAndUnknownNamesMeanSystem() {
        assertEquals("dark", StateCodec.decode("""{"settings":{"format":2,"theme":"dark"}}""").settings.theme)
        assertEquals("system", StateCodec.decode("""{"settings":{"format":2,"theme":"system"}}""").settings.theme)
        assertEquals("system", StateCodec.decode("""{"settings":{"format":2,"theme":"purple"}}""").settings.theme)
    }

    @Test
    fun upgradeFrom050MovesDarkToSystemAndKeepsLight() {
        assertEquals("system", StateCodec.decode("""{"settings":{"theme":"dark"}}""").settings.theme)
        assertEquals("light", StateCodec.decode("""{"settings":{"theme":"light"}}""").settings.theme)
    }

    @Test
    fun darkChosenSince100StaysDarkAfterSaving() {
        val upgraded = StateCodec.decode("""{"settings":{"theme":"dark","decimal_places":2}}""")
        val chosenDark = upgraded.copy(settings = upgraded.settings.copy(theme = "dark"))
        val reread = StateCodec.decode(StateCodec.encode(chosenDark))
        assertEquals("dark", reread.settings.theme)
        assertEquals(2, reread.settings.decimalPlaces)
        assertEquals("system", StateCodec.decode(StateCodec.encode(upgraded)).settings.theme)
    }

    @Test
    fun historyCapIsKeptInRange() {
        assertEquals(500, historyCap("500", unlimited = false, current = 1000))
        assertEquals(1, historyCap("0", unlimited = false, current = 1000))
        assertEquals(10000, historyCap("99999", unlimited = false, current = 1000))
        assertNull(historyCap("500", unlimited = true, current = 1000))
    }

    @Test
    fun blankHistoryCapKeepsTheCurrentOne() {
        assertEquals(250, historyCap("  ", unlimited = false, current = 250))
        assertEquals(1000, historyCap("", unlimited = false, current = null))
    }
}
