<!-- last_updated: 2026-12-08 -->
<!-- Authoring guidance: dev-docs/specs/README_SPEC.instructions.md -->
<!-- rumdl-disable MD033 MD041 -->
<p align="center">
  <img src="assets/icons/icon-github-readme.svg" alt="PlainTextFinCalc app icon" width="96">
</p>

<h1 align="center">PlainTextFinCalc</h1>

<p align="center">
  A high precision calculator for everyday figures and financial calculations, with a saved calculation history.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-informational" alt="License: MIT"></a>
  <a href="https://play.google.com/store/apps/details?id=com.plaintxtoffice.fincalc"><img src="https://img.shields.io/badge/platform-Android-3DDC84" alt="Platform: Android, on Google Play"></a>
</p>

<p align="center">
  <a href="#download">Download</a> ·
  <a href="docs/USER_MANUAL.md">User manual</a> ·
  <a href="https://plaintxtoffice.com/apps/plain-text-fin-calc/">Website</a>
</p>
<!-- rumdl-enable MD033 MD041 -->

---

## About

PlainTextFinCalc helps you check figures, review how you reached a total, and
reuse earlier results without retyping them. Your calculation history and
settings stay on each device between sessions; they do not sync across devices.
PlainTextFinCalc is open source under the MIT License.

## Features

- Calculate with decimals, parentheses, powers, and base-10 logarithms. Decimal
  arithmetic gives `0.1 + 0.2 = 0.3`.
- Review saved calculations and reuse their full-precision results in the
  graphical apps: on Android, on iPhone and iPad, and on Windows.
- Export the calculation history as CSV from the Android app. The iPhone and
  iPad app and the Windows graphical app also export CSV, and the Windows
  graphical app can save a plain text history with your choice of time zone,
  date and time formats, seconds, and UTC offsets.
- Choose light or dark appearance and full precision or 0–6 displayed decimal
  places. Display rounding leaves saved results unchanged.
- Use an optional RPN (reverse Polish notation) input mode in the Android app
  (version 0.5.0 and later), the iPhone and iPad app, and the Windows app. RPN
  mode has a four-level stack and **ENTER**, **x↔y**, and **DROP** keys. Results
  match algebraic entry, each calculation goes into the history as its
  equivalent expression, and CSV exports add the keys pressed in an `rpn_input`
  column. On Windows, the terminal interface and command line take RPN as typed
  lines such as `3 4 +`, and the plain text export lists the keys on an
  `RPN input:` line under each RPN calculation.
- Use a graphical window, a terminal interface, or a command-line calculator on
  Windows.
- Send a bug report or feature request from the Android, iPhone, and iPad apps
  with **Send Feedback**, or from the Windows app with **Help** >
  **Send Feedback...**.

## What's New

PlainTextFinCalc is the new name for Fin Calc. Compared with Fin Calc 0.3.1
on Google Play:

- The source code is open under the MIT License.
- Android: the same calculator and saved history, now named PlainTextFinCalc.
- iPhone and iPad: a new app with the same decimal
  calculator, a saved history, the optional RPN input mode, named sessions, CSV
  and plain text export through the share sheet, and **Copy Result** on any
  saved calculation.
- Windows: save the history as plain text, choosing the time
  zone, date and time formats, whether to show seconds, and UTC offsets.

## App Screenshot

### Windows GUI

<!-- rumdl-disable MD033 -->
<a href="platform/windows/assets/screenshots/windows-calculator.png">
  <img src="platform/windows/assets/screenshots/windows-calculator.png"
       alt="PlainTextFinCalc for Windows, showing saved calculations and a numeric keypad"
       width="440">
</a>
<!-- rumdl-enable MD033 -->

Windows graphical app.

### Android

<!-- rumdl-disable MD033 -->
<a href="platform/android/assets/screenshots/android-calculator.png">
  <img src="platform/android/assets/screenshots/android-calculator.png"
       alt="PlainTextFinCalc for Android in the light theme, showing saved calculations"
       width="280">
</a>
<!-- rumdl-enable MD033 -->

Calculator view from an earlier Android release, under the app's former name.

<!-- Add an actual iOS capture when one is available. -->

## Download

| Platform | Download | Notes |
| --- | --- | --- |
| Android | [Google Play](https://play.google.com/store/apps/details?id=com.plaintxtoffice.fincalc) | Version 1.1.0 |
| Windows | [Microsoft Store](https://apps.microsoft.com/detail/9PG99T2RP05D) | Version 0.2.0, updates automatically |
| Windows | [Latest installer](https://github.com/PlainTxtOffice/plain-text-fin-calc/releases/latest/download/plain-text-fin-calc-setup.exe) | Version 0.2.0, signed installer |

## User Manual

See the [User Manual](docs/USER_MANUAL.md) for installation, setup, usage, and
troubleshooting.

## Feedback

Bug reports and feature requests are welcome. Email
[feedback@plaintxtoffice.com](mailto:feedback@plaintxtoffice.com) or use the
[feedback form](https://plaintxtoffice.com/feedback/) on plaintxtoffice.com. In
the Android, iPhone, and iPad apps, choose **Settings** > **Send Feedback**; in
Android 0.5.0, it is in the **⋮** menu. The Windows
app has **Help** > **Send Feedback...**.

## License

PlainTextFinCalc is open source under the [MIT License](LICENSE). Copyright
2026 Plain Text Office LLC.
