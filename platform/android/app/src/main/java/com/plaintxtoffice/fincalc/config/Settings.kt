package com.plaintxtoffice.fincalc.config

/**
 * User preferences; null precision/cap means full precision/unlimited history. [theme] is "system",
 * "light", or "dark"; System follows the device. [inputMode] is "algebraic" or "rpn".
 * [numberCommas] adds thousands commas to numbers on screen only (see groupDigits).
 */
data class Settings(
    val decimalPlaces: Int? = null,
    val theme: String = "system",
    val maxHistoryEntries: Int? = 1000,
    val inputMode: String = "algebraic",
    val numberCommas: Boolean = true,
)
