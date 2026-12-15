package com.plaintxtoffice.fincalc.ui

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class LinksTest {
    @Test
    fun privacyPolicyOpensTheAppsOwnPage() {
        assertEquals("https://plaintxtoffice.com/apps/plain-text-fin-calc/privacy/", PRIVACY_POLICY_URL)
    }

    @Test
    fun aboutRowsFollowTheSharedOrderAndOpenTheAppsPages() {
        assertEquals(listOf("Website", "Privacy Policy", "Terms of Service", "User Manual", "Send Feedback"),
            AboutRow.entries.map { it.title })
        assertEquals("https://plaintxtoffice.com/apps/plain-text-fin-calc/", AboutRow.WEBSITE.url)
        assertEquals("https://plaintxtoffice.com/apps/plain-text-fin-calc/terms/", AboutRow.TERMS_OF_SERVICE.url)
        assertEquals("https://github.com/PlainTxtOffice/plain-text-fin-calc/blob/main/docs/USER_MANUAL.md",
            AboutRow.USER_MANUAL.url)
        assertNull(AboutRow.SEND_FEEDBACK.url)
    }

    @Test
    fun feedbackSubjectsNameTheirKind() {
        assertEquals("PlainTextFinCalc bug report (Android)", feedbackSubject(FeedbackKind.BUG_REPORT))
        assertEquals("PlainTextFinCalc feature request (Android)", feedbackSubject(FeedbackKind.FEATURE_REQUEST))
    }

    @Test
    fun feedbackDetailsNameVersionBuildSystemAndDevice() {
        assertEquals("\n\n---\nPlainTextFinCalc 1.1.0 (8)\nAndroid 16 (API 36)\nGoogle Pixel 9",
            feedbackDetails("1.1.0", 8, "16", 36, "Google", "Pixel 9"))
    }

    @Test
    fun bugReportHintUsesTheSharedWording() {
        assertEquals("For a bug, please include what you did and what happened.", BUG_REPORT_HINT)
    }

    @Test
    fun webFormIsTheFeedbackPage() {
        assertEquals("https://plaintxtoffice.com/feedback/", FEEDBACK_FORM_URL)
    }

    @Test
    fun versionLineShowsTheBuild() {
        assertEquals("Version 1.1.0 (8)", versionLine("1.1.0", 8))
    }
}
