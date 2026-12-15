package com.plaintxtoffice.fincalc.domains.calc

import java.math.BigDecimal
import java.math.RoundingMode

/** Largest decimal exponent shown as plain digits; matches the 28-digit engine precision. */
private const val PLAIN_EXPONENT_LIMIT = 28

/**
 * Write a result as plain digits, like the Windows and iOS apps, so 500 + 500 shows 1000
 * rather than 1E+3. Values beyond the engine's 28-digit range keep scientific notation so
 * they stay readable.
 */
fun plainResult(value: BigDecimal): String {
    val stripped = value.stripTrailingZeros()
    val exponent = stripped.precision() - stripped.scale() - 1
    return if (exponent in -PLAIN_EXPONENT_LIMIT..PLAIN_EXPONENT_LIMIT) stripped.toPlainString()
    else stripped.toString()
}

/**
 * Round for presentation only; history and reuse always keep the original value. Halves
 * round away from zero (half up), as on financial calculators: 2.345 shows as 2.35 and
 * -2.345 as -2.35 at two places.
 */
fun formatResult(value: String, places: Int?): String {
    return try {
        val decimal = value.toBigDecimal()
        when {
            // Results saved before plain display may still read like 1E+3.
            places == null -> plainResult(decimal)
            decimal.precision() - decimal.scale() + places > 28 -> value
            else -> decimal.setScale(places, RoundingMode.HALF_UP).toPlainString()
        }
    } catch (error: NumberFormatException) { value }
}

/** A number as typed or shown: digits with an optional fraction, or a scientific form such as 1E+30. */
private val NUMBER = Regex("""(?<![\d.])\d+(?:\.\d*)?(?:[eE][+-]?\d+)?""")

/**
 * Add a comma every three digits of each number's integer part, for display only: 1234567.8901 shows as
 * 1,234,567.8901 and a typed 1234. as 1,234. Always "," and ".", whatever the device locale, because the
 * app always writes "." for decimals. Signs, operators and fraction digits are left as they are, and
 * scientific forms such as 1E+30 stay ungrouped. Copies, exports and saved data keep the plain text.
 */
fun groupDigits(text: String): String = NUMBER.replace(text) { match ->
    val number = match.value
    if (number.contains('e', ignoreCase = true)) return@replace number
    val point = number.indexOf('.').let { if (it < 0) number.length else it }
    val whole = number.substring(0, point)
    val grouped = whole.reversed().chunked(3).joinToString(",").reversed()
    grouped + number.substring(point)
}
