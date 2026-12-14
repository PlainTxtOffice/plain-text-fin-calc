package com.plaintxtoffice.fincalc.ui

import com.plaintxtoffice.fincalc.adapters.StateCodec
import com.plaintxtoffice.fincalc.config.Settings
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class SettingsChoicesTest {
    @Test
    fun appearanceChoicesAreSystemLightDarkWithSystemTheDefault() {
        assertEquals(listOf("System", "Light", "Dark"), APPEARANCES.map { it.second })
        assertEquals("system", Settings().theme)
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
        assertEquals("dark", StateCodec.decode("""{"settings":{"theme":"dark"}}""").settings.theme)
        assertEquals("system", StateCodec.decode("""{"settings":{"theme":"system"}}""").settings.theme)
        assertEquals("system", StateCodec.decode("""{"settings":{"theme":"purple"}}""").settings.theme)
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
