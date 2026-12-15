package com.plaintxtoffice.fincalc.ui

import android.app.AlertDialog
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.view.Gravity
import android.util.TypedValue
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.core.net.toUri
import com.plaintxtoffice.fincalc.R

/** The app's page on plaintxtoffice.com. */
const val WEBSITE_URL = "https://plaintxtoffice.com/apps/plain-text-fin-calc/"
/** The app's own privacy page, a child of its page on plaintxtoffice.com. */
const val PRIVACY_POLICY_URL = "https://plaintxtoffice.com/apps/plain-text-fin-calc/privacy/"
/** The app's own Terms of Service page. */
const val TERMS_URL = "https://plaintxtoffice.com/apps/plain-text-fin-calc/terms/"
/** The full user manual on GitHub, updated without an app release. */
const val USER_MANUAL_URL = "https://github.com/PlainTxtOffice/plain-text-fin-calc/blob/main/docs/USER_MANUAL.md"
/** The feedback web form, for people without an email app. */
const val FEEDBACK_FORM_URL = "https://plaintxtoffice.com/feedback/"
/** The hint the Plain Text Office apps show above Report a Bug. */
const val BUG_REPORT_HINT = "For a bug, please include what you did and what happened."
/** Bug reports and feature requests. */
const val FEEDBACK_EMAIL = "feedback@plaintxtoffice.com"

/** What a feedback email is about; named in its subject. */
enum class FeedbackKind(val label: String) {
    BUG_REPORT("bug report"),
    FEATURE_REQUEST("feature request"),
}

/** Subject in the form shared by the Plain Text Office apps, such as `PlainTextFinCalc bug report (Android)`. */
fun feedbackSubject(kind: FeedbackKind): String = "PlainTextFinCalc ${kind.label} (Android)"

/**
 * Lines under the writer's message that tell support which app version and build, Android version, and
 * device a report is about. Calculations and history are never included.
 */
fun feedbackDetails(version: String, build: Long, androidRelease: String, apiLevel: Int, manufacturer: String, model: String): String =
    "\n\n---\nPlainTextFinCalc $version ($build)\nAndroid $androidRelease (API $apiLevel)\n$manufacturer $model"

/** "Version 1.1.0 (8)" for the About screen. */
fun versionLine(version: String, build: Long): String = "Version $version ($build)"

/** One link row of the About screen, in the order Plain Text Office apps share. Send Feedback has no URL. */
enum class AboutRow(val title: String, val url: String?) {
    WEBSITE("Website", WEBSITE_URL),
    PRIVACY_POLICY("Privacy Policy", PRIVACY_POLICY_URL),
    TERMS_OF_SERVICE("Terms of Service", TERMS_URL),
    USER_MANUAL("User Manual", USER_MANUAL_URL),
    SEND_FEEDBACK("Send Feedback", null),
}

/** Opens [uri] in a browser, or shows the address when no browser is installed. */
fun Context.openLink(uri: Uri, title: String) {
    try { startActivity(Intent(Intent.ACTION_VIEW, uri)) }
    catch (_: ActivityNotFoundException) {
        AlertDialog.Builder(this).setTitle(title).setMessage("No browser is available.\n$uri")
            .setPositiveButton("OK", null).show()
    }
}

/** A full-width tappable row for a dialog's choices, with the theme's touch ripple. */
private fun Context.dialogRow(title: String, onClick: () -> Unit): TextView = TextView(this).apply {
    text = title
    textSize = 17f
    setTextColor(primaryTextColor())
    minHeight = dp(48)
    gravity = Gravity.CENTER_VERTICAL
    setPadding(dp(24), dp(8), dp(24), dp(8))
    val ripple = TypedValue()
    theme.resolveAttribute(android.R.attr.selectableItemBackground, ripple, true)
    setBackgroundResource(ripple.resourceId)
    isClickable = true
    setOnClickListener { onClick() }
}

/** The Send Feedback screen: email a bug report or feature request, or use the web form. */
fun Context.sendFeedback(version: String, build: Long) {
    val content = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(0, dp(8), 0, 0) }
    content.addView(TextView(this).apply {
        setText(R.string.feedback_intro)
        setPadding(dp(24), 0, dp(24), dp(8))
    })
    content.addView(TextView(this).apply {
        // A bare TextView uses the muted colour, which sets the hint apart from the intro.
        text = BUG_REPORT_HINT
        setPadding(dp(24), 0, dp(24), dp(8))
    })
    val dialog = AlertDialog.Builder(this).setTitle("Send Feedback")
        .setView(ScrollView(this).apply { addView(content) })
        .setPositiveButton("Done", null).create()
    content.addView(dialogRow("Report a Bug") { dialog.dismiss(); emailFeedback(FeedbackKind.BUG_REPORT, version, build) })
    content.addView(dialogRow("Request a Feature") {
        dialog.dismiss(); emailFeedback(FeedbackKind.FEATURE_REQUEST, version, build)
    })
    content.addView(dialogRow("Use the Web Form") { dialog.dismiss(); openLink(FEEDBACK_FORM_URL.toUri(), "Send Feedback") })
    dialog.show()
}

/**
 * Drafts a feedback email naming the app version, Android version, and device, which the sender can
 * see and delete. Points to the web form when no mail app is installed.
 */
private fun Context.emailFeedback(kind: FeedbackKind, version: String, build: Long) {
    val draft = Intent(Intent.ACTION_SENDTO, "mailto:".toUri())
        .putExtra(Intent.EXTRA_EMAIL, arrayOf(FEEDBACK_EMAIL))
        .putExtra(Intent.EXTRA_SUBJECT, feedbackSubject(kind))
        .putExtra(Intent.EXTRA_TEXT, feedbackDetails(version, build, Build.VERSION.RELEASE, Build.VERSION.SDK_INT,
            Build.MANUFACTURER, Build.MODEL))
    try { startActivity(draft) }
    catch (_: ActivityNotFoundException) {
        AlertDialog.Builder(this).setTitle("Send Feedback")
            .setMessage("No email app is set up on this device. Use the web form, or write to $FEEDBACK_EMAIL.")
            .setPositiveButton("OK", null).show()
    }
}

/** The About screen: icon, name, version and build, links, and license. */
fun Context.showAbout(version: String, build: Long) {
    val content = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(0, dp(16), 0, dp(8)) }
    content.addView(ImageView(this).apply {
        setImageDrawable(packageManager.getApplicationIcon(packageName))
        importantForAccessibility = ImageView.IMPORTANT_FOR_ACCESSIBILITY_NO
    }, LinearLayout.LayoutParams(dp(96), dp(96)).apply { gravity = Gravity.CENTER_HORIZONTAL })
    fun centered(text: String, size: Float) = TextView(this).apply {
        this.text = text; textSize = size; gravity = Gravity.CENTER
        setPadding(dp(24), dp(4), dp(24), 0)
    }
    content.addView(centered("PlainTextFinCalc", 22f).apply { setTextColor(primaryTextColor()) })
    content.addView(centered(versionLine(version, build), 15f))
    content.addView(centered(getString(R.string.about_tagline), 15f).apply {
        setPadding(dp(24), dp(4), dp(24), dp(12))
    })
    val dialog = AlertDialog.Builder(this).setTitle("About")
        .setView(ScrollView(this).apply { addView(content) })
        .setPositiveButton("Done", null).create()
    AboutRow.entries.forEach { row ->
        content.addView(dialogRow(row.title) {
            val url = row.url
            if (url == null) sendFeedback(version, build) else openLink(url.toUri(), row.title)
        })
    }
    content.addView(centered("Open source under the MIT License\n© 2026 Plain Text Office LLC", 13f).apply {
        setPadding(dp(24), dp(12), dp(24), 0)
    })
    dialog.show()
}
