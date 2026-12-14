package com.plaintxtoffice.fincalc

import com.plaintxtoffice.fincalc.domains.calc.ExpressionBuilder
import org.junit.Assert.assertEquals
import org.junit.Test

class UseResultTest {
    private fun builderWith(vararg symbols: String) = ExpressionBuilder().apply { symbols.forEach { add(it) } }

    @Test fun replacesTheNumberBeingTyped() {
        val builder = builderWith("5", "+", "3", "7")
        builder.insertResult("10.25")
        assertEquals(listOf("5", "+", "10.25"), builder.symbols())
    }

    @Test fun replacesAnEarlierResult() {
        val builder = ExpressionBuilder()
        builder.insertResult("1E-30")
        builder.insertResult("42")
        assertEquals(listOf("42"), builder.symbols())
    }

    @Test fun appendsAfterAnOperator() {
        val builder = builderWith("5", "+")
        builder.insertResult("10")
        assertEquals(listOf("5", "+", "10"), builder.symbols())
    }

    @Test fun isNegatedAfterALoneMinus() {
        val builder = builderWith("5", "*", "-")
        builder.insertResult("2")
        assertEquals(listOf("5", "*", "-2"), builder.symbols())
    }
}
