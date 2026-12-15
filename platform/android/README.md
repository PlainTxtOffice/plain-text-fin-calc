# PlainTextFinCalc for Android

Native Kotlin calculator with decimal arithmetic, reusable calculation history,
System, Light, and Dark appearance, display precision settings, an optional RPN
input mode, and CSV export.

## Build and run

Open this directory in Android Studio. Install Android SDK Platform 37 and let
Gradle sync. Select the **app** configuration and an Android 8.0 (API 26) or
newer device or emulator, then click Run.

The project uses Android Gradle Plugin 9.5.1 and the included Gradle 9.9.1
wrapper. Gradle runs on the JDK 25 toolchain pinned in
`gradle/gradle-daemon-jvm.properties` and downloads it on first use when no
matching JDK is installed. Set `ANDROID_HOME` to your SDK directory, or let
Android Studio create an ignored `local.properties` with `sdk.dir`. Python is
not required.

Open `platform/android/` itself rather than the repository root. Android
Studio's `.idea/` directories and `*.iml` files are ignored local IDE state; do
not move them between project roots. The Gradle project files and wrapper are
shared.

From this directory in PowerShell:

```powershell
.\gradlew.bat testDebugUnitTest lintDebug assembleDebug
.\gradlew.bat installDebug
```

The debug APK is `app/build/outputs/apk/debug/app-debug.apk`.

## Using the calculator

Enter an expression with the keypad and tap **=**. Tap a saved result to reuse
its full precision. **C** clears input; **⌫** deletes the last character.
Use **log**, parentheses, and a positive value for base-10 logarithms.

Settings also offer an RPN (reverse Polish notation) input mode under
**Input mode**; **Algebraic** is the default. RPN mode was added in version
0.5.0. In RPN mode the keypad
has **ENTER**, **x↔y** (swap), and **DROP** in place of **=** and the
parentheses. Type a number, tap **ENTER**, type the next number, and tap an
operator: `3 ENTER 4 +` gives 7. The display shows the X register, labeled
**X**, with a line labeled **Y** for the Y register above it; the stack holds
four numbers. **±**
changes the sign of the number being typed or of X. **C** clears the number
being typed, or the whole stack when none is being typed. Each operator and
**log** adds a line to the history as the equivalent expression and result, such
as `3 + 4` and `= 7`. Tapping a saved result puts it on the stack. A key that
needs more numbers than the stack holds shows `Too few operands`. Changing the
input mode clears the number being entered and the stack; history is kept.

The layout follows the window's size, not the device's orientation. Phones
show the history above the display and keypad, or beside them on their side.
A tablet held upright keeps that order, with the display across the full width
and the keypad in a centered column. A window at least 840 dp wide and 480 dp high, such as a
tablet on its side, shows the display and keypad on the left and a History
panel on the right, filling just over half the width and starting from the top
with new results added underneath. Tablet layouts use larger text, especially
in the history.

The top bar has two buttons. **History** (clock icon) holds Start Session,
End Session, Export Text, Export CSV, and Clear History. **Settings** (gear
icon) opens Settings, which saves each change as you make it and ends with Send
Feedback and About rows. About shows the version and build, and links to the website,
privacy policy, terms of service, user manual, and Send Feedback.

Send Feedback offers three choices: Report a Bug and Request a Feature draft a
message to `feedback@plaintxtoffice.com`, ending with the app version and
build, Android version, and device model, and Use the Web Form opens
`https://plaintxtoffice.com/feedback/` in a browser.
Settings provide full precision or 0–6 decimal places, the input mode,
light/dark appearance, and a history limit of 1–10,000 entries or Unlimited.
Export opens Android's
document picker and writes UTF-8 CSV with
`timestamp,expression,result,rpn_input` columns. `rpn_input` holds the keys of
a calculation made in RPN mode, such as `3 ENTER 4 +`, and is empty for
algebraic entries.

History and settings are saved in app-private `calculator.json`. The RPN stack
is not saved there; it is kept only in the activity's saved instance state.
Uninstalling or
clearing app data removes them; export anything you want to retain first. The
app requests no network or storage permissions and disables Android backup.
Each platform keeps its own history; there is no cross-device synchronization.

## Arithmetic and validation

The engine uses `BigDecimal`, 28 significant digits, and half-even rounding.
Display rounding does not change stored results. Unary minus binds more tightly
than powers, and powers associate to the right, matching the Windows engine.

Inputs are limited to 128 tokens and 2,048 characters. The mobile engine bounds
decimal exponents to ±9,999 to keep calculations
responsive. These limits are narrower than Python Decimal's range. Logarithms
and fractional powers use decimal series with guard digits; their final digit
can differ from the Windows implementation.

Unit tests cover calculation errors, history reuse, settings, failed saves,
restart persistence, CSV escaping, RPN mode (stack behavior, equality with
algebraic results, storage, and export), and 59 reference calculations
generated from
`platform/windows/plain_text_fin_calc/domains/calc/evaluator.py`. The reference
values live in `app/src/test/resources/python-reference.json`.

## Release preparation

Google Play listing images and guidance are in
[store assets](assets/store/README.md).

The application ID is `com.plaintxtoffice.fincalc`; the current version is
`1.1.0` with version code `11`. It compiles against API 37 and targets API 36.

```powershell
.\gradlew.bat bundleRelease
```

This creates a bundle named after the app and version, such as
`app/build/outputs/bundle/release/plain-text-fin-calc-0.5.0-7-release.aab`.
Gradle signs it when `keystore.properties` exists in `platform/android/`; copy
`keystore.properties.example` to create it and fill in your upload key. Without
that file the bundle is **unsigned**. Keep the key and passwords outside version
control. Increment the version code before subsequent Play releases. This
project does not include store submission credentials or upload automation.

## Source layout

- `domains/calc/`: decimal arithmetic, expression input, the RPN stack,
  history, formatting.
- `config/`: settings values.
- `adapters/`: JSON persistence and CSV output.
- `application/`: calculator sessions and background Android lifecycle state.
- `ui/`: keypad, history, settings, and visual presentation.
- `MainActivity.kt`: activity lifecycle and document picker integration.

## Feedback

Send bug reports and feature requests with **Send Feedback** in the app's
Settings or About screen, by email to
[feedback@plaintxtoffice.com](mailto:feedback@plaintxtoffice.com), or through
the [feedback form](https://plaintxtoffice.com/feedback/).

## License

PlainTextFinCalc is open source under the repository's
[MIT License](../../LICENSE). Copyright 2026 Plain Text Office LLC.
