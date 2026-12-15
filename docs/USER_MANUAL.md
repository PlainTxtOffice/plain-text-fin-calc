---
last_updated: 2026-12-15
version: 6.10.0
product_versions:
  windows: "0.2.0"
  ios: "1.1.0"
  android: "1.1.0"
generated_from: "dev-docs/specs/USER_MANUAL_SPEC.instructions.md"
---

# User Manual

## Overview

PlainTextFinCalc is a calculator for exact decimal arithmetic. It adds,
subtracts, multiplies, divides, raises to powers, and takes base-10 logarithms
using decimal numbers, so `0.1 + 0.2` gives `0.3` rather than a binary rounding
error. Every successful calculation is saved to a scrolling list called the
history, which you can reuse, clear, and export as a CSV file. The Windows
graphical app can also save the history as plain text.

PlainTextFinCalc has an optional RPN (reverse Polish notation) input mode, in
which numbers go onto a stack and each operator uses the last two numbers. RPN
mode is in Android 0.5.0 and later, in iOS 1.0.0, and in Windows 0.1.1 and
later. The Windows app has it in the graphical window, the terminal interface,
and the command line. See
[Calculate in RPN Mode](#calculate-in-rpn-mode).

<!-- Verified from: platform/ios/PlainTextFinCalc/Config/Settings.swift [InputMode] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/config/Settings.kt [Settings.inputMode] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/config/settings.py [Settings.input_mode, INPUT_MODES] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [RpnStack, run_line] -->

PlainTextFinCalc is for anyone who wants predictable decimal results and a
running record of their calculations, such as when checking figures or totals.

<!-- Verified from: platform/windows/pyproject.toml [project.description] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/evaluator.py [evaluate] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow] -->

PlainTextFinCalc runs on three platforms. Each keeps its own saved history and
settings; nothing is synchronized between them. The Android app is available on
Google Play, and the Windows app on the Microsoft Store and GitHub Releases. The
iOS app was not released. PlainTextFinCalc is open source under the MIT License.

| Platform | Interfaces | Version | Status |
| --- | --- | --- | --- |
| Windows | Graphical window, terminal interface, and command line | 0.2.0 on GitHub, 0.1.1 on the Microsoft Store | Available on GitHub Releases and the Microsoft Store |
| iOS (iPhone and iPad) | Touch app | 1.1.0 | Not released |
| Android | Touch app | 1.1.0 | Available on Google Play |

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/app.py [select_interface] -->
<!-- Verified from: platform/windows/pyproject.toml [project.version] -->
<!-- Verified from: platform/ios/PlainTextFinCalc.xcodeproj/project.pbxproj [MARKETING_VERSION, TARGETED_DEVICE_FAMILY] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Config/PathHandler.swift [PathHandler] -->
<!-- Verified from: platform/android/app/build.gradle.kts [versionName] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [CalculatorModel] -->
<!-- Verified from: the public Google Play page for com.plaintxtoffice.fincalc, checked 2026-12-06; dev-docs/OPEN_ITEMS.md -->

## Installation and Setup

### Check System Requirements

| Platform | Requirement |
| --- | --- |
| Windows | 64-bit Windows 10 or 11. Running from source needs Python 3.14. |
| iOS | iOS or iPadOS 26.4 or newer on an iPhone or iPad. |
| Android | Android 8.0 (API level 26) or newer. |

<!-- Verified from: platform/windows/pyproject.toml [requires-python] -->
<!-- Verified from: platform/ios/PlainTextFinCalc.xcodeproj/project.pbxproj [IPHONEOS_DEPLOYMENT_TARGET, TARGETED_DEVICE_FAMILY] -->
<!-- Verified from: platform/android/app/build.gradle.kts [minSdk] -->

Running the Windows app from source also uses the PySide6 (6.7 or newer),
Textual (6.6 or newer), and Typer (0.21 or newer) packages. The installer
includes them.

<!-- Verified from: platform/windows/pyproject.toml [project.dependencies] -->

### Install PlainTextFinCalc

#### Install on Windows

The Windows app runs on 64-bit Windows 10 or 11. Get it from the
[Microsoft Store](https://apps.microsoft.com/detail/9PG99T2RP05D), which updates
it automatically, or use the signed installer from GitHub:

1. Download the latest installer,
   [plain-text-fin-calc-setup.exe](https://github.com/PlainTxtOffice/plain-text-fin-calc/releases/latest/download/plain-text-fin-calc-setup.exe).
1. Open the downloaded file and follow the setup steps. If Windows asks whether
   to allow the app to make changes, choose **Yes**.
1. Open **Start** and choose **PlainTextFinCalc**. The calculator window
   opens.

The GitHub installer puts the program in
`C:\Program Files\Plain Text Office\PlainTextFinCalc`. That copy keeps your
history and settings in `%LOCALAPPDATA%\fin-calc`, so installing a newer
version keeps them. The Microsoft Store copy keeps its own history and
settings in a separate folder; see
[Data Files on Windows](#data-files-on-windows).

Developers can also run the app from its source code, as the
[Windows README](../platform/windows/README.md) describes. Run that way, it
keeps its saved data in its project folder.

<!-- Verified from: platform/windows/dev-docs/build_instructions/advanced_installer/plain-text-fin-calc.aip [ProductName, Manufacturer, MsiShortsComponent] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/config/path_handler.py [DEV_ROOT, ROOT_DIR] -->

<!-- Verified from: platform/windows/main.py -->
<!-- Verified from: platform/windows/plain_text_fin_calc/config/path_handler.py [IS_COMPILED, USER_DATA_DIR] -->

#### Install on iOS and Android

Install the Android app from
[Google Play](https://play.google.com/store/apps/details?id=com.plaintxtoffice.fincalc).
It requires Android 8.0 or later and requests no network or storage
permissions.

The iOS app was not released and is not available to download.

The app appears as **PlainTextFinCalc** on the iOS Home Screen and in the
Android app launcher. Its identifier is `com.plaintxtoffice.fincalc` on both
iOS and Android.

<!-- Verified from: platform/ios/PlainTextFinCalc.xcodeproj/project.pbxproj [PRODUCT_BUNDLE_IDENTIFIER, INFOPLIST_KEY_CFBundleDisplayName] -->
<!-- Verified from: platform/android/app/build.gradle.kts [applicationId, minSdk] -->
<!-- Verified from: the public Google Play page for com.plaintxtoffice.fincalc, checked 2026-12-06 -->
<!-- Verified from: platform/android/app/src/main/res/values/strings.xml [app_name] -->
<!-- Verified from: platform/android/app/src/main/AndroidManifest.xml -->

### Set Up PlainTextFinCalc for First Use

No setup is required. On first start, PlainTextFinCalc uses its default
settings: full precision, a limit of 1,000 saved history entries, and the
**System** appearance, which follows the light or dark setting of Windows or
the device. The first calculation or settings change creates the data files. To
change the defaults, see [Settings and Preferences](#settings-and-preferences).

<!-- Verified from: platform/windows/plain_text_fin_calc/config/settings.py [Settings] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_store.py [load_history, write_history] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Config/Settings.swift [Settings] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/config/Settings.kt [Settings] -->

### Uninstall PlainTextFinCalc on Windows

These steps are for the copy installed from GitHub, version 0.2.0 and later.
Windows removes the Microsoft Store copy's history and
settings with it; see [Data Files on Windows](#data-files-on-windows).

Deleted data cannot be recovered, so [export your
history](#export-history-to-csv) to another folder first if you want a copy.

1. Close every PlainTextFinCalc window.
1. Open Windows **Settings**, and choose **Apps** > **Installed apps**.
1. Next to PlainTextFinCalc, choose **...** > **Uninstall**, and then choose
   **Uninstall** again to confirm. The setup window opens.
1. Choose **Next**, and then choose **Remove Installation**.
1. Choose what else to remove. Both boxes start unticked, which keeps your
   data:
   - **Also remove my settings and history** deletes your settings, your
     history, and the log files.
   - **Also remove my exported files** deletes everything in the `exports`
     folder inside the app's data folder. Files you exported to other folders
     stay.
1. Choose **Remove**, and then choose **Finish**. PlainTextFinCalc no longer
   appears in **Installed apps**.

In version 0.1.1, uninstalling always keeps your data. To remove it, delete the
[data folder](#data-files-on-windows) yourself.

<!-- Verified from: platform/windows/dev-docs/build_instructions/advanced_installer/plain-text-fin-calc.aip [VerifyRemoveDlg, FC_RemoveSettings, FC_RemoveExports, AI_CustomARPName] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/data_removal.py [remove_settings_and_history, remove_exports] -->

## Starting the Program

### Start PlainTextFinCalc

#### Start on Windows

To open the installed app, open **Start** and choose **PlainTextFinCalc**. The
graphical window opens. To choose an interface, run the app from its project
folder, and run every command from the `platform/windows/` folder.

| To open | Command |
| --- | --- |
| A menu that asks which interface to use | `.venv/Scripts/python.exe -m plain_text_fin_calc.main` |
| The graphical window | `.venv/Scripts/python.exe -m plain_text_fin_calc.main --gui` |
| The terminal interface | `.venv/Scripts/python.exe -m plain_text_fin_calc.main --tui` |
| The command-line help | `.venv/Scripts/python.exe -m plain_text_fin_calc.main --cli` |

You can use `.venv/Scripts/fin-calc.exe` in place of
`.venv/Scripts/python.exe -m plain_text_fin_calc.main` in any command, for
example `.venv/Scripts/fin-calc.exe --gui`.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/app.py [select_interface] -->
<!-- Verified from: platform/windows/pyproject.toml [project.scripts] -->

When you start without an option, PlainTextFinCalc shows this menu:

```text
Choose an interface:
  1. GUI (python -m plain_text_fin_calc.main --gui)
  2. TUI (python -m plain_text_fin_calc.main --tui)
  3. CLI prompt (python -m plain_text_fin_calc.main --cli)
  q. Quit
Selection:
```

Type `1`, `2`, or `3` (or `gui`, `tui`, or `cli`) and press **Enter**. Type
`q` to leave without starting. Any other entry shows
`Enter 1, 2, 3, or q.` If input comes from a file or another program instead
of the keyboard, the menu is not shown; give an option or a command instead.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/launch.py [choose_interface] -->

What to expect on startup:

- **Graphical window**: a window titled **PlainTextFinCalc** opens with your
  saved history, an empty display, and the keypad.
- **Terminal interface**: the screen shows a **PlainTextFinCalc** header,
  your saved history, the prompt `Enter an expression and press Enter.`, and an
  entry field with the hint `Example: 0.1 + 0.2 or log(100)`.
- **Command line**: `--cli` opens a persistent `fin-calc>` prompt. Commands
  such as `calculate` print their output and return to the system shell. See
  [Use the Windows Command Line](#use-the-windows-command-line).

When **Input mode** is set to RPN, the terminal interface
instead shows
`Enter numbers and operators separated by spaces and press Enter.` and the
hint `Example: 3 4 + or 100 log`, and the persistent prompt is
`fin-calc rpn>`. See [Calculate in RPN Mode](#calculate-in-rpn-mode).

If the saved data folder cannot be used, PlainTextFinCalc prints
`Unable to start calculator:` followed by the reason.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow.__init__] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.compose, _RPN_IDLE_TEXT, _RPN_PLACEHOLDER] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/repl.py [_RPN_PROMPT] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/app.py [select_interface] -->

A packaged Windows program opens the graphical window when started without
options. It accepts the same options and commands.

<!-- Verified from: platform/windows/main.py -->

#### Start on iOS and Android

Tap **PlainTextFinCalc** on the iOS Home Screen or in the Android app launcher.
The calculator opens with your saved history, the display, and the keypad. On
iOS and Android, an empty history shows `Results appear here.` and
`Tap one to reuse it.`

On Android, the status line shows `Loading…` while saved data loads, and the
**History** and **Settings** buttons do not open until it finishes. If the saved
data cannot be read, the status line shows
`Could not load saved history and settings. Defaults are in use.`

<!-- Verified from: platform/ios/PlainTextFinCalc/PlainTextFinCalcApp.swift [PlainTextFinCalcApp] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/TapeView.swift [TapeView] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/DisplayView.swift [DisplayView] -->
<!-- Verified from: platform/android/app/src/main/AndroidManifest.xml -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/CalculatorView.kt [CalculatorView.empty] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [ScreenState, CalculatorModel.init] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [showHistoryMenu, openSettings, openFeedback] -->

### Quit PlainTextFinCalc

- **Windows graphical window**: choose **File** > **Exit**, or close the
  window. PlainTextFinCalc finishes saving history before it closes.
- **Windows terminal interface**: press **Ctrl+Q**.
- **Windows command line**: at `fin-calc>`, type `exit` or `quit`, press
  **Ctrl+C**, or end input (**Ctrl+Z**, then **Enter**). One-shot commands end
  on their own.
- **iOS and Android**: the app has no quit command. Leave it as you leave any
  app. Your history is already saved: iOS finishes saving when the app moves
  to the background, and Android saves each change as soon as it is made.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/menus/menu_bar.py [build_menu_bar] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow.closeEvent] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.BINDINGS] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/PlainTextFinCalcApp.swift [PlainTextFinCalcApp.body] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [commit] -->

## Getting Around

The touch apps and the Windows graphical window share the same layout:

- **History**: the list of saved calculations, each shown as
  `expression = result`, newest at the bottom. iOS and Android show the
  expression on one line and `= result` on the next, aligned to the right.
  On iOS and Android, a long result stays on one line and shrinks to fit.
- **Display**: the expression you are entering, or the result after you
  evaluate. A status line under it shows errors.
- **Keypad**: number, operator, and action keys.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow.__init__] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.body] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/CalculatorView.kt [CalculatorView] -->

The keypad has these keys on every platform:

| Key | What it does |
| --- | --- |
| **0**–**9**, **.** | Enter a number. |
| **+**, **-**, **\***, **/**, **^** | Add, subtract, multiply, divide, or raise to a power. |
| **(**, **)** | Group part of an expression. |
| **log** | Start a base-10 logarithm, such as `log ( 100 )`. |
| **±** | Change the sign of the number being entered. |
| **C** | Clear the whole expression. History is not affected. |
| **←** (Windows) or **⌫** (iOS, Android) | Delete the last character. |
| **=** | Evaluate the expression and save it to the history. |

The iOS and Android keys, display, and history show **×** for multiply, **÷**
for divide, and **−** for subtract and for negative numbers.
Saved history and CSV exports keep `*`, `/`, and `-`.

In RPN mode, three keys change: **x↔y** replaces **(**, **DROP** replaces **)**,
and **ENTER** replaces **=**. A line for Y appears above the display. It starts
with `Y:` on Windows; on iOS and Android it is labeled **Y** and the display is
labeled **X**. See [Calculate in RPN Mode](#calculate-in-rpn-mode).

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/keypad.py [BUTTON_LAYOUT, RPN_KEYS] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/display.py [DisplayView.set_rpn_mode, DisplayView.set_y] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/KeypadView.swift [KeypadView.keyRows, KeypadView.tallKey, KeypadKey.label, KeyLabels] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/TapeView.swift [TapeView.row] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/KeypadView.kt [KeyLabels, KeypadView] -->

### Tour the Calculator

The graphical window and the touch apps differ in their menus and a few
layout details:

| Platform | Menus | Layout and feedback |
| --- | --- | --- |
| Windows graphical window | A menu bar with **File**, **Edit**, and **Help**. | Errors appear in red under the expression. Export and settings messages appear in the status bar at the bottom. You can type on the keyboard instead of clicking keys. |
| iOS | A **History** menu (clock icon) on the left of the top bar and a **Settings** button (gear icon) on the right. | On an iPhone in portrait, the keypad fills the lower half of the screen. On an iPhone in landscape, the history moves to the left and the display and keypad to the right. On an iPad held upright, the history sits above a full-width display and a centered keypad. In a wide window, such as an iPad on its side, the calculator is on the left and the history fills a larger panel on the right, oldest first. Tablet layouts use larger text. Keys and errors give haptic feedback. If iOS closes the app in the background, the expression you were entering returns when you reopen it. |
| Android | A **History** button (clock icon) on the left of the top bar and a **Settings** button (gear icon) on the right. | On a phone in landscape, the history moves to the left and the display and keypad to the right. On a tablet held upright, the history sits above a full-width display and a centered keypad. In a wide window, such as a tablet on its side, the calculator is on the left and the history fills a larger panel on the right, oldest first. Tablet layouts use larger text. |

The iOS and Android top bar, **Settings**, **About**, and **Send Feedback**
screens described in this manual are in the development builds. Android 0.5.0
has one **⋮** menu with the same commands, and its settings have **Save** and
**Cancel** buttons.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/menus/menu_bar.py [build_menu_bar] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/display.py [DisplayView] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_export_history, RootWindow.keyPressEvent] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.toolbarContent, RootView.body] -->
<!-- Verified from: platform/ios/PlainTextFinCalc.xcodeproj/project.pbxproj [INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone, INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [buildViews] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/CalculatorView.kt [CalculatorView.init] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/WindowLayout.kt [LayoutKind, WindowLayout.kind, WindowLayout.historyFromTop] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/CalculatorLayout.swift [CalculatorLayout.choose, textScale] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/TapeView.swift [isSidePanel] -->

#### Tour the Windows Terminal Interface

The terminal interface has a header, a bordered history, a result line, an entry
field, and a footer that includes **Quit** (**Ctrl+Q**) and **Clear input**
(**Esc**). You type whole expressions into the entry field. The history is for
reading only.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp] -->

#### Tour the Windows Command Line

Start with `--cli` to keep a `fin-calc>` prompt open for repeated calculations.
Type an expression without quotes and press **Enter**. Use `history` to show
saved calculations, `help` for instructions, and `exit` or `quit` to leave.

One-shot use has the form
`plain_text_fin_calc.main [OPTION] COMMAND [ARGUMENT]`. The commands are
`calculate` and `history`. Add `--help` after any command to see its help.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/app.py [app] -->

### Find Help

| Platform | Where to find help |
| --- | --- |
| Windows graphical window | **Help** > **Keyboard Shortcuts** lists keyboard keys. **Help** > **About...** shows the version and links to the website, privacy policy, terms of service, user manual, and **Send Feedback**. **Help** > **Send Feedback...** offers an email draft or the website feedback form for bug reports and feature requests. |
| Windows command line | Add `--help`, as in `.venv/Scripts/python.exe -m plain_text_fin_calc.main calculate --help`. |
| iOS | **Settings** > **About** shows the version and build, and links to the website, privacy policy, terms of service, user manual, and **Send Feedback**. **Settings** > **Send Feedback** opens the same feedback screen for bug reports and feature requests. |
| Android | **Settings** > **About** shows the version and build, and links to the website, privacy policy, terms of service, user manual, and **Send Feedback**. **Settings** > **Send Feedback** opens the same feedback screen for bug reports and feature requests. |

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/help_dialogs.py [show_shortcuts] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/about_dialog.py [AboutDialog] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/menus/menu_bar.py [build_menu_bar] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/commands.py [calculate] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/SettingsView.swift [SettingsView.body] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [showHistoryMenu, openSettings, openFeedback] -->

## Everyday Tasks

### Enter and Evaluate an Expression

Expressions use numbers, `+`, `-`, `*`, `/`, `^`, parentheses, and `log( )`
for base-10 logarithms. Operators follow the usual order: parentheses and
`log` first, then a leading minus sign, then powers, then multiplication and
division, then addition and subtraction. Powers group from the right, so
`2 ^ 3 ^ 2` is `512`. A leading minus sign belongs to its number, so
`-2 ^ 2` is `4`.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/evaluator.py [module docstring, _Parser] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/Evaluator.swift [Evaluator] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/Evaluator.kt [Evaluator] -->
<!-- Verified from: platform/android/app/src/test/resources/python-reference.json -->

Results that cannot be calculated show one of these messages:

| Message | Meaning |
| --- | --- |
| `Division by zero` | The expression divides by zero. |
| `Log undefined for non-positive values` | `log` was given zero or a negative number. |
| `Expected '(' after log` | `log` is not followed by an opening parenthesis. |
| `Mismatched parentheses` | An opening parenthesis has no matching closing one. |
| `Invalid exponentiation:` followed by the values | The power cannot be calculated, such as `0 ^ 0` or a fractional power of a negative number. |
| `Result out of range` | The result is too large or too small. See [Understand Precision and Limits](#understand-precision-and-limits). |
| `Unexpected end of expression` | The expression ends with an operator. |
| `Unexpected token after expression` | Something follows a complete expression, such as `2(3)` typed on Windows. |

An unmatched parenthesis inside `log` shows
`Mismatched parentheses in log` on Windows and iOS.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/evaluator.py [_Parser] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/Evaluator.swift [Parser] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/DecimalMath.swift [power] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/Evaluator.kt [Parser] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/DecimalMath.kt [power] -->

When you build an expression with keys, PlainTextFinCalc ignores keys that do
not fit at that point and shows `Invalid input:` followed by the key. For
example:

- A number cannot directly follow `)` or `log`, and `(` or `log` cannot
  directly follow a number. Type an operator between them.
- `)` is accepted only when an opening parenthesis is still open.
- A number can have only one decimal point. Starting a number with `.`
  enters `0.`.
- After an operator or `(`, the `-` key starts a negative number. Other
  operators after an operator are ignored.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/expression.py [ExpressionBuilder] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_token] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/ExpressionBuilder.swift [ExpressionBuilder] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/ExpressionBuilder.kt [ExpressionBuilder] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [press] -->

In the Windows graphical window and the iOS and Android apps:

1. Click or tap keypad keys. In the Windows window, or on iOS with a hardware
   keyboard, you can also type digits, `.`, `+`, `-`, `*`, `/`, `^`, `(`, and
   `)`, and press **L** to enter `log`.
1. Click or tap **=**. On a keyboard, press **Enter** on Windows or **Return**
   on iOS.

The display shows the result, and the calculation is added to the history. On
iOS and Android, you can select and copy the display text. On iOS and Android,
the keypad stops accepting keys when the expression reaches 128 symbols or 2,048
characters.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/keypad.py [KEY_MAP] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow.keyPressEvent, RootWindow._on_evaluate] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.pressHardwareKey] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Application/CalculatorSession.swift [evaluate] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/DisplayView.swift [DisplayView] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [press, calculate] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/CalculatorView.kt [CalculatorView] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/ExpressionBuilder.kt [add] -->

#### Enter an Expression in the Windows Terminal Interface

1. Type the whole expression in the entry field, such as `0.1 + 0.2` or
   `log(100)`.
1. Press **Enter**.

The result line shows `Result:` and the answer, the history updates, and the
entry field clears. If the expression is not valid, the result line shows
`Error:` and the reason, and your entry stays so you can correct it.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.on_input_submitted] -->

#### Enter an Expression on the Windows Command Line

From `platform/windows/`:

```powershell
.venv/Scripts/python.exe -m plain_text_fin_calc.main calculate "0.1 + 0.2"
```

PlainTextFinCalc prints `0.3` and saves the calculation. Quote the
expression. If it starts with a minus sign, put `--` before it:

```powershell
.venv/Scripts/python.exe -m plain_text_fin_calc.main calculate -- "-2 ^ 2"
```

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/commands.py [calculate] -->

Typed expressions in the terminal interface and on the command line follow
these rules:

- Numbers may use scientific notation, such as `1.5e3`.
- Spaces are optional between symbols, but a space never joins two numbers.
- The limit is 2,048 characters and 128 symbols.
- Any other character, such as `x` or `,`, shows
  `Invalid input at character` and its position.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/parsing.py [parse_expression] -->

### Correct or Clear the Current Expression

These keys change only the expression you are entering. They never change the
saved history.

| To | Windows graphical window | iOS | Android |
| --- | --- | --- | --- |
| Delete the last character | **←** or **Backspace** | **⌫**, or **Delete** on a hardware keyboard | **⌫** |
| Clear the whole expression | **C** or **Esc** | **C**, or **Esc** on a hardware keyboard | **C** |
| Change the sign of the current number | **±** | **±** | **±** |

Deleting removes one digit of a number, or the whole last operator,
parenthesis, or `log`. In the Windows terminal interface, edit the entry field
as usual, or press **Esc** to clear it. In RPN mode, these keys act on the
number being typed and the stack; see
[Calculate in RPN Mode](#calculate-in-rpn-mode).

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow.keyPressEvent] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/expression.py [ExpressionBuilder.backspace, ExpressionBuilder.toggle_sign] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.action_clear_input] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.pressHardwareKey] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/ExpressionBuilder.kt [backspace, toggleSign] -->

### Continue From a Result

After you evaluate, the result stays in the display as the start of the next
expression. This applies to the Windows graphical window, iOS, and Android.
In RPN mode, the result stays on the stack instead; see
[Calculate in RPN Mode](#calculate-in-rpn-mode).

- Press an operator to continue from the result, such as `+ 5`.
- Press a digit, `.`, `(`, or **log** to start a new expression instead.

Continuing uses the result's full precision, even when the display rounds it.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/expression.py [ExpressionBuilder.insert_result, ExpressionBuilder._continue_from_result] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/ExpressionBuilder.swift [continueFromResult] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/ExpressionBuilder.kt [add] -->

### Reuse a Result From the History

Click or tap a line in the history to place its result into the current
expression with its full precision.

A reused result replaces the number you are entering or the previous answer.
For example, tapping `6` while entering `2 * 9` changes the input to `2 * 6`.
If the input is empty or ends with an operator or `(`, the result is inserted
there. On iOS and Android, a result reused right after the minus sign of a
negative number, as in `2 * -`, becomes negative.

On iOS, you can also touch and hold a line, then choose **Use Result**, or
choose **Copy Result** to copy the full-precision result. The Windows terminal
interface and command line cannot reuse results.

On iOS and Android, you can also touch and hold the number on the display, then
choose **Copy**. It copies the number as shown, but without commas. This is in
Android 1.1.0 and later, and in development on iOS.

In RPN mode, a reused result goes onto the stack; see
[Calculate in RPN Mode](#calculate-in-rpn-mode).

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/expression.py [ExpressionBuilder.insert_result] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_result_clicked] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/tape.py [TapeView._on_item_clicked] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.compose] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/ExpressionBuilder.swift [insertResult] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/TapeView.swift [TapeView.row] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/ExpressionBuilder.kt [insertResult] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/TapeView.kt [Rows.onBindViewHolder] -->

### Calculate in RPN Mode

RPN (reverse Polish notation) is an optional way to enter calculations.
Instead of entering an expression and **=**, you put numbers onto a stack,
and each operator uses the last two numbers. RPN mode is in Android 0.5.0
and later, in iOS 1.0.0, and in every interface of Windows 0.1.1 and later.

To turn it on, open the settings and set **Input mode** to
**RPN (reverse Polish notation)**. On iOS and Android the change applies at
once; on Windows, click **OK**. See [Change Settings](#change-settings).
Algebraic entry, described in
[Enter and Evaluate an Expression](#enter-and-evaluate-an-expression), stays the
default.

The keypad description below applies to the iOS and Android apps and the
Windows graphical window. In the Windows terminal interface and on the
command line you type RPN lines instead; see
[Type RPN Lines on Windows](#type-rpn-lines-on-windows).

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/settings_dialog.py [SettingsDialog] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/SettingsView.swift [SettingsView.body] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/SettingsDialog.kt [showSettings] -->
<!-- Verified from: platform/android/app/src/main/res/values/strings.xml [settings_input_mode, settings_input_mode_rpn] -->

The stack holds up to four numbers. The last number is called X and the one
before it Y; see [About X and Y](#about-x-and-y). In RPN mode, the keypad and
display work as follows:

| Key or line | What it does in RPN mode |
| --- | --- |
| **0**–**9**, **.** | Enter a number. Starting a number with **.** enters `0.`. |
| **ENTER** (in place of **=**) | Finishes the number being typed and puts a copy of it on the stack. The next number you type replaces the copy. |
| **x↔y** (in place of **(**) | Swaps X and Y. |
| **DROP** (in place of **)**) | Removes X from the stack. |
| **+**, **-**, **\***, **/**, **^** | Calculates Y, the operator, then X, such as Y − X or Y ÷ X, and replaces both numbers with the result. |
| **log** | Replaces X with its base-10 logarithm. |
| **±** | Changes the sign of the number being typed. When no number is being typed, changes the sign of X. |
| **C** | Clears the number being typed. When no number is being typed, clears the whole stack. History is not affected. |
| **⌫** (iOS, Android) or **←** (Windows) | Deletes the last character of the number being typed. |
| Display | Shows X: the number being typed, or the last number on the stack. When the stack is empty, shows `0` on iOS and Android and nothing on Windows. On iOS and Android, the line is labeled **X**. |
| Y line above the display | Shows the value of Y, or no value when there is none. The line is labeled **Y** on iOS and Android and starts with `Y:` on Windows. |

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/keypad.py [RPN_KEYS, KeypadView.set_input_mode] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._press_rpn, RootWindow._refresh_display] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [RpnStack.press] -->

<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/KeypadView.swift [KeypadKey.label, KeypadView.rpnTopRow, KeypadView.tallKey] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/DisplayView.swift [DisplayView.yLine] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/RpnStack.swift [RpnStack] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/KeypadView.kt [KeypadView] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/CalculatorView.kt [CalculatorView.yRegister, CalculatorView.labelledLine] -->
<!-- Verified from: platform/android/app/src/main/res/values/strings.xml [key_swap, key_drop, key_enter, rpn_x_label, rpn_y_label] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [RpnStack.press] -->

For example, to add 3 and 4:

1. Click or tap **3**, then **ENTER**. The display shows `3`, and the Y line
   above it shows `3` (`Y: 3` on Windows).
1. Click or tap **4**. The display shows `4`.
1. Click or tap **+**. The display shows `7`, and the history gains `3 + 4`
   with `= 7`.

The result stays on the stack, so you can keep going: **5** and then **×**
gives `35` and adds `7 × 5` with `= 35` to the history. In the Windows graphical
window the key is **\***, and the history lines read `3 + 4 = 7` and
`7 * 5 = 35`.

These rules apply:

- Only X and Y are shown. When the stack already holds four numbers, a new
  number discards the oldest one. When an operator or **DROP** shortens a
  full stack, the oldest number is kept and copied into the place that opens
  up.
- The **-** key always subtracts. To enter a negative number, type the number
  and then use **±**.
- A number can have up to 28 digits and one decimal point.
- **Decimal places** rounds X and Y on screen, but not a number while you
  type it. The stack keeps full precision, and results equal those of the
  same calculation in algebraic entry.
- Each operator and **log** adds one calculation to the history, written as the
  equivalent expression and its result, such as `3 + 4` or `log ( 100 )`. A
  negative number is written with its minus sign, as in `3 - -5`. **ENTER**,
  **x↔y**, **DROP**, **±**, **C**, and the delete key add nothing to the
  history.
- The keys of each calculation are saved with it and appear in CSV exports;
  see [Read the Exported CSV File](#read-the-exported-csv-file). On Windows,
  they also appear in plain text exports; see
  [Export a Plain Text History on Windows](#export-a-plain-text-history-on-windows).
  The history itself does not show them.
- Clicking or tapping a line in the history, or choosing **Use Result** on iOS,
  puts that result on the stack as X. It replaces a number being typed or the
  copy made by **ENTER**.
- Changing **Input mode** clears the number being entered and the stack.
  History is kept.
- The stack is not part of your saved history. On iOS and Android, if the
  system closes the app in the background, the stack and the number being
  typed return when you reopen it. On Windows, the stack starts empty each
  time the program starts.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [RpnStack, MAX_LEVELS, MAX_ENTRY_DIGITS] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow.__init__, RootWindow._run_rpn, RootWindow._on_result_clicked, RootWindow._apply_settings] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/RpnStack.swift [RpnStack, maxLevels, maxEntryDigits] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Application/CalculatorSession.swift [insertResult, applySettings] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [SceneStorage rpn.levels, rpn.entry] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [RpnStack, MAX_LEVELS, MAX_ENTRY_DIGITS] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [apply, reuse, shownExpression, shownY, updateSettings] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [onSaveInstanceState] -->

A key that cannot be used shows a message under the display and changes
nothing; a number being typed stays as it is.

| Message | Meaning |
| --- | --- |
| `Too few operands` | An operator or **x↔y** needs two numbers on the stack, and **ENTER**, **DROP**, or **log** needs one. A number being typed counts as one. |
| `Invalid input:` followed by the key | The number already has 28 digits, or it already has a decimal point. In the Windows graphical window, typing **(** or **)** on the keyboard also shows it. |

Calculations that cannot be completed show the same messages as algebraic
entry, such as `Division by zero`,
`Log undefined for non-positive values`, and `Result out of range`.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [RpnStack.press, RpnStack._require, RpnStack._add_digit, RpnStack._add_point] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._run_rpn] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/RpnStack.swift [tooFewOperands, press] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [needing, digit, point] -->

#### About X and Y

X and Y are the names RPN calculators give to the last two numbers on the
stack. They are positions, not variables: a number moves from X to Y when
another number goes onto the stack after it.

The two positions are:

- **X**: the number you are typing, or the last number on the stack, shown on
  the large line of the display
- **Y**: the number entered before X, shown on the small line above the display

An operator always calculates Y, the operator, then X. Entering `8`, **ENTER**,
`2`, and then the divide key divides 8 by 2. If the two numbers are in the wrong
order, **x↔y** swaps them. Two older numbers, called Z and T, can wait on the
stack behind Y; the keypad interfaces do not show them.

<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/DisplayView.swift [DisplayView.registerLabel] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/CalculatorView.kt [CalculatorView.labelledLine] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [RpnStack.press] -->

#### Type RPN Lines on Windows

The Windows terminal interface and command line take RPN as
a typed line: numbers, operators, and words separated by spaces, such as
`3 4 +`. The line runs from left to right when you press **Enter**.

| Part of the line | What it does |
| --- | --- |
| A number, such as `3`, `0.5`, or `-5` | Puts the number on the stack. A negative number has its minus sign attached. A number can have up to 28 digits; scientific notation, such as `1e3`, is not accepted. |
| `+`, `-`, `*`, `/`, `^` | Calculates Y, the operator, then X, and replaces both numbers with the result. A `-` on its own always subtracts. |
| `log` | Replaces X with its base-10 logarithm. |
| `enter` | Puts a copy of X on the stack, as the **ENTER** key does. Numbers are already separate, so `3 4 +` needs no `enter`. |
| `swap` | Swaps X and Y. |
| `drop` | Removes X from the stack. |
| `chs` | Changes the sign of X. |
| `clear` | Clears the whole stack. History is not affected. |

The words can be typed in capitals or lowercase. The stack rules, the history
lines, and the saved keys are the same as with the keypad, and a line is
limited to 2,048 characters and 128 parts. Each operator and `log` adds one
calculation to the history, so `3 4 + 5 *` adds `3 + 4 = 7` and `7 * 5 = 35`.

A line either runs completely or not at all. If any part cannot be used, the
error is shown, nothing is saved, and the stack stays as it was before the
line. The messages are `Too few operands`, `Invalid input:` followed by the
part that was not understood, such as `Invalid input: 3+4`, and the
calculation messages of algebraic entry, such as `Division by zero`.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [run_line, RpnStack.number, _WORD_KEYS] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/application/session.py [CalculatorSession.run_rpn_line] -->

In the terminal interface:

1. Set **Input mode** to RPN before you start the terminal interface; it
   reads the setting when it starts and cannot change it. The result line
   shows `Enter numbers and operators separated by spaces and press Enter.`
1. Type a line, such as `3 4 +`, and press **Enter**.

The result line shows the stack on one line, with X last, such as
`Y: 7  X: 5`. It shows every number on the stack, named T, Z, Y, and X,
rounded to **Decimal places**, or `Stack is empty.` The history updates and the
entry field clears. After an error, the result line shows `Error:` and the
reason, and your entry stays so you can correct it. **Esc** clears the entry
field and keeps the stack.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.__init__, CalculatorApp.on_input_submitted, CalculatorApp.action_clear_input, CalculatorApp._idle_text] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [format_stack_lines] -->

At the persistent prompt, type `config input_mode rpn` to switch to RPN and
`config input_mode algebraic` to switch back. The prompt reads
`fin-calc rpn>` in RPN mode, and each line prints the stack, one number per
line with X last:

```text
fin-calc rpn> 3 4 +
X: 7
fin-calc rpn> 5
Y: 7
X: 5
fin-calc rpn> *
X: 35
fin-calc rpn> 8 0 /
Error: Division by zero
fin-calc rpn> history
3 + 4 = 7
7 * 5 = 35
```

The example assumes empty history and full-precision display. `history`,
`help`, `config`, `exit`, and `quit` work as in algebraic entry, and `help`
describes RPN lines. The stack lasts until you leave the prompt or change the
input mode. See [Use the Persistent Prompt](#use-the-persistent-prompt).

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/repl.py [_read_expressions, _run_calculation, _RPN_HELP] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/settings/values.py [parse_setting] -->

For a single calculation, add `--rpn` to `calculate`. From
`platform/windows/`:

```powershell
.venv/Scripts/python.exe -m plain_text_fin_calc.main calculate --rpn "3 4 +"
```

PlainTextFinCalc prints `7`, the last number on the stack, rounded to
**Decimal places**, and saves every calculation in the line. Each command
starts with an empty stack. `calculate` reads RPN only with `--rpn`, and
reads an expression without it, whatever **Input mode** is set to. A line
that leaves the stack empty prints `Error: Stack is empty`. If the line
starts with a minus sign, put `--` before it:

```powershell
.venv/Scripts/python.exe -m plain_text_fin_calc.main calculate --rpn -- "-5 3 *"
```

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/commands.py [calculate] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/application/session.py [CalculatorSession.calculate_rpn] -->

### Review Saved History

The history shows your saved calculations in every interface, oldest at the top.
Results in the history follow the **Decimal places** setting. To list saved
history on the Windows command line, from `platform/windows/`:

```powershell
.venv/Scripts/python.exe -m plain_text_fin_calc.main history
```

Each line has the form `expression = result`. The command only reads the
history; it does not change it.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/commands.py [history] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [format_history_line] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/TapeView.swift [TapeView.row] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/TapeView.kt [Rows.onBindViewHolder] -->

PlainTextFinCalc keeps up to the history limit set in
[Settings and Preferences](#settings-and-preferences) and removes the oldest
calculations first when the limit is reached.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/history.py [History.append] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/History.swift [History.append] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/History.kt [trimHistory] -->

### Clear Saved History

Clearing removes every saved calculation on that device. It cannot be undone,
so export the history first if you want to keep it.

1. Choose **Clear History**:
   - Windows graphical window: **File** > **Clear History**, or right-click
     the history.
   - iOS: the **History** menu. It is unavailable when the history is empty.
   - Android: the **History** button.
1. Confirm when asked. The confirming button is **Yes** on Windows and
   **Clear** on iOS and Android (in `Clear History?`). To keep your history,
   choose **No** on Windows or **Cancel** on iOS and Android.

The Windows terminal interface and command line cannot clear history.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/menus/menu_bar.py [build_menu_bar] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/tape.py [TapeView.contextMenuEvent] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_clear_history] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Application/CalculatorSession.swift [clearHistory] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.toolbarContent, RootView.body] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [clearHistory] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [showHistoryMenu, openSettings, openFeedback] -->

### Understand Precision and Limits

PlainTextFinCalc keeps 28 significant digits and rounds the 28th digit half
to even. For example, `1 / 3` gives `0.3333333333333333333333333333` on every
platform. The **Decimal places** setting only rounds what you see, half up
(see [Settings and Preferences](#settings-and-preferences)); saved and reused
results keep their full precision.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/evaluator.py [evaluate] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/DecimalMath.swift [DecimalMath.precision, roundToPrecision] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/DecimalMath.kt [context] -->
<!-- Verified from: platform/android/app/src/test/resources/python-reference.json -->

The platforms differ in range and in how full-precision results look:

| Platform | Range of results | How full-precision results look |
| --- | --- | --- |
| Windows | Much wider than the mobile apps; for example, `10 ^ 1000000` is `Result out of range`. | Plain digits with trailing zeros removed, such as `7` for `0.07 * 100` and `2` for `log(100)`. Zero never shows a minus sign. Results beyond 28 digits from the decimal point use scientific notation. |
| iOS | About 1E-128 to 1E165. | Plain digits. |
| Android | Powers of ten from -9,999 to 9,999. | Plain digits with trailing zeros removed, such as `1000` for `500 + 500`. Results beyond 28 digits from the decimal point use scientific notation. |

Logarithms and fractional powers are computed differently on each platform,
so their last digit can differ between platforms.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/evaluator.py [evaluate, result_text] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/DecimalMath.swift [exp, log10] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/DecimalMath.kt [checked, ln, exp] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [calculate] -->

## Settings and Preferences

All platforms have the same three settings, and **Input mode** and
**Commas in numbers** (in development on iOS). The Windows graphical
window adds plain text export options. On iOS and Android, each change takes
effect as soon as you make it. On Windows, changes take effect when you click
**OK**. Settings are kept between runs.

| Setting | Default | Accepted values | How to change it |
| --- | --- | --- | --- |
| **Decimal places** | Full precision | **Full precision**, or 0 through 6 | Settings on each platform |
| **Commas in numbers** (in development on iOS) | On | On or off | Settings on each platform |
| **Appearance** | System | **System**, **Light**, or **Dark** | Settings on each platform |
| Maximum history entries | 1,000 | 1 through 10,000, or **Unlimited** | Settings on each platform |
| **Input mode** | Algebraic | **Algebraic** or **RPN (reverse Polish notation)** | Settings on each platform |
| **Plain text export (.txt)** | Local date headings and 24-hour times to the minute | Choose a zone, date order, clock style, seconds, and UTC offsets | Windows graphical Settings |

<!-- Verified from: platform/windows/plain_text_fin_calc/config/settings.py [Settings] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/history.py [DEFAULT_HISTORY_CAP, MIN_HISTORY_CAP, MAX_HISTORY_CAP] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [MAX_DECIMAL_PLACES] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Config/Settings.swift [Settings] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/config/Settings.kt [Settings] -->

- **Decimal places** rounds results on the display and in the history. Shorter
  results are padded with zeros. If rounding would need more than 28 digits, the
  full result is shown. On every platform, a result exactly halfway between two
  choices rounds half up, away from zero, as on financial calculators: at two
  places, `2.345` shows as `2.35` and `-2.345` as `-2.35`.

<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/Formatting.swift [Formatting.formatResult] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/Formatting.kt [formatResult] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [format_result] -->

- **Commas in numbers** separates thousands with commas, so `1234567.89` shows
  as `1,234,567.89`. Commas appear while you type, in results, and in the
  history. They are on screen only: saved, copied, and exported numbers stay
  plain, and so does the output of the Windows command line. Numbers in
  scientific notation have no commas. This setting is in Android 1.1.0 and
  later, in Windows 0.2.0 and later, and in development on iOS.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [group_thousands, group_numbers_in_text] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/Formatting.swift [Formatting.groupThousands, Formatting.groupNumbers] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/Formatting.kt [groupDigits] -->

- **Appearance** chooses light or dark colors. **System**, the default,
  follows the light or dark setting of Windows or the device, and changes
  with it while the app is open.
- Maximum history entries sets how many calculations are kept. Lowering it
  removes the oldest calculations: right away on Windows, and when you close
  Settings on iOS and Android.
- **Input mode** chooses algebraic entry or RPN; see
  [Calculate in RPN Mode](#calculate-in-rpn-mode). Changing it clears the
  number being entered and the stack. History is kept. It is in Android
  0.5.0 and later, in iOS 1.0.0, and in Windows 0.1.1 and later.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [format_result] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/settings_dialog.py [SettingsDialog, INPUT_MODE_EXPLANATION] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/Formatting.swift [formatResult] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/Formatting.kt [formatResult] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._apply_settings] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Application/CalculatorSession.swift [applySettings] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [updateSettings] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/SettingsView.swift [SettingsView.body] -->
<!-- Verified from: platform/android/app/src/main/res/values/strings.xml [settings_input_mode, settings_input_mode_algebraic, settings_input_mode_rpn, settings_input_mode_explanation] -->

### Change Settings

1. Open the settings: **Edit** > **Settings...** in the Windows graphical
   window, or the **Settings** button (gear icon) on iOS and Android.
1. Choose **Decimal places** and **Appearance**.
1. Turn **Commas in numbers** (in development on iOS) on or off.
1. Choose **Input mode**: **Algebraic** or
   **RPN (reverse Polish notation)**. On iOS, it is under **Input**.
1. Turn on **Unlimited**, or turn it off and enter the maximum number of
   history entries.
1. On Windows, use **Plain text export (.txt)** to choose a time zone and format
   the export's dates and times. The preview updates as you change the options.
1. On Windows, save your changes with **OK**, or choose **Cancel** to discard
   them. On iOS and Android, each change is saved as you make it; choose
   **Done** to close Settings. A new history limit applies when Settings
   closes.

The history fields are labeled differently on each platform:

| Platform | Unlimited switch | Limit field |
| --- | --- | --- |
| Windows | **Unlimited** | **Max history entries:** |
| iOS | **Unlimited**, under **History** | **Max entries** |
| Android | **Unlimited history** | **Maximum history entries (1–10,000)** |

What happens with an out-of-range limit or a failed save depends on the
platform:

| Platform | Limit outside 1 to 10,000 | Settings cannot be saved |
| --- | --- | --- |
| Windows | The field accepts only allowed values. | The status bar shows `Saving settings failed:` and the reason. The new settings apply until you close the window. |
| iOS | Changed to the nearest allowed value when Settings closes. | The status line shows `Settings could not be saved`. |
| Android | Changed to the nearest allowed value when Settings closes. An empty field keeps the current limit. | The status line shows `Could not save. Your previous history is unchanged.` Your previous settings stay in effect. |

On Windows, the terminal interface and command line use the same settings and
read them each time they start. The `fin-calc>` prompt can also change them
with `config`; see [Use the Persistent Prompt](#use-the-persistent-prompt).
The terminal interface cannot edit settings. You can also edit the settings
file by hand; see [Edit the Windows Data Files](#edit-the-windows-data-files).
The one-shot `calculate` command does not follow **Input mode**; it reads RPN
only with `--rpn`.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/settings_dialog.py [SettingsDialog] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_open_settings, RootWindow._apply_settings] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/application/session.py [load_session] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.__init__] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/repl.py [run_repl] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/SettingsView.swift [SettingsView.body, selectedSettings] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Application/CalculatorSession.swift [applySettings] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/SettingsDialog.kt [showSettings] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [submit] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [commit] -->

## Importing and Exporting

You can export your saved history as a CSV file on every platform.
PlainTextFinCalc cannot import history or other files. Exports always contain
full-precision results without commas, whatever the **Decimal places** and
**Commas in numbers** settings.

<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_export.py [write_history_csv] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Adapters/HistoryExport.swift [formatCSV] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/adapters/HistoryExport.kt [write] -->

### Start a Named Session

In the development builds for iOS, Android, and the Windows graphical window,
choose **Start Session** and enter a name such as `Kitchen remodel`. The name
appears at the top left of the calculator. The expression, RPN stack, and
visible history start empty. Earlier calculations stay saved, subject to
your history limit. Reusing a name starts another fresh session.

| Platform | Start or end a session | Save the current history as text |
| --- | --- | --- |
| iOS | **History** > **Start Session…** or **End Session** | **History** > **Export Text** |
| Android | **History** > **Start Session…** or **End Session** | **History** > **Export Text** |
| Windows graphical window | **File** > **Start Session...** or **End Session** | **File** > **Export History...**, then choose **Plain Text History (*.txt)** |

The text file begins with the session name and includes only that session’s
retained calculations. The active session survives closing and reopening the
app. Choose **End Session** to return to the full history. CSV export and
**Clear History** apply to the entire saved history even during a session.

<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [toolbarContent] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [showHistoryMenu, openSettings, openFeedback] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_start_session, RootWindow._on_export_history] -->

### Export History to CSV

1. Choose the export command for your platform (see the table below).
1. Choose where to save or send the file.
1. Confirm the save.

| Platform | Command | Where you choose the location | Suggested name |
| --- | --- | --- | --- |
| Windows graphical window | **File** > **Export History...** | The **Export History** dialog, starting in the `exports` folder; click **Save** | `plain-text-fin-calc-history.csv` (`history.csv` in 0.1.1 and earlier) |
| iOS | **History** menu > **Export CSV** | The share sheet, which can also send the file | `plain-text-fin-calc-history.csv` |
| Android | **History** > **Export CSV** | Android's file picker | `plain-text-fin-calc-history.csv` |

On Windows and Android, saving over an existing file replaces it, and the
status bar or status line reports the result. On Windows, a name without
`.csv` gets it added, and the message is `Exported history to` and the path,
or `Export failed:` and the reason. On Android, it is `History exported.` or
`Could not export history. Choose another location and try again.` On iOS,
**Export CSV** is unavailable when the history is empty. The Windows terminal
interface and command line cannot export.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_export_history] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/config/path_handler.py [EXPORTS_DIR] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_export.py [write_history_csv] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.toolbarContent, HistoryCSV] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [export, showHistoryMenu] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [export] -->

### Read the Exported CSV File

The file is UTF-8 text with a header row and one row per calculation, oldest
first.

| Column | What it contains |
| --- | --- |
| `timestamp` | When the calculation was made, as an ISO 8601 date and time in UTC. |
| `expression` | The expression as shown in the history. |
| `result` | The full-precision result. |
| `rpn_input` | In Android 0.5.0 and later, in iOS 1.0.0, and in Windows 0.1.1 and later. The keys of a calculation made in RPN mode, such as `3 ENTER 4 +`. Empty for calculations made in algebraic entry. |

A field that contains a comma, quotation mark, or line break is enclosed in
quotation marks. Example from Windows:

```csv
timestamp,expression,result,rpn_input
2026-10-25T14:03:07.512345+00:00,0.1 + 0.2,0.3,
2026-10-25T14:03:20.104211+00:00,1 / 3,0.3333333333333333333333333333,
```

<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_export.py [write_history_csv] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_evaluate] -->

Example from Android, with one calculation made in algebraic entry and one in
RPN mode:

```csv
timestamp,expression,result,rpn_input
2026-11-23T12:00:00.250Z,1 / 3,0.3333333333333333333333333333,
2026-11-23T12:00:05.125Z,3 + 4,7,3 ENTER 4 +
```

In `rpn_input`, the keys are separated by spaces. Each number appears whole,
with its sign, rather than digit by digit. `ENTER`, `SWAP` (**x↔y**), `DROP`,
and `LOG` stand for those keys, `CHS` for **±** used to change the sign of X,
and `+`, `-`, `*`, `/`, and `^` for the operators. A result reused from the
history appears as its number. **C**, **⌫**, and numbers you cleared are not
recorded. At most 64 keys are kept for one calculation; when earlier keys
were left out, the field starts with `...`. A line typed in the Windows
terminal interface or on the command line is recorded the same way, so
`3 4 +` is recorded without `ENTER` and `swap` as `SWAP`.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [_log_key, MAX_KEYS, run_line] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Adapters/HistoryExport.swift [formatCSV] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/RpnStack.swift [RpnStack] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/adapters/HistoryExport.kt [write] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [logged, MAX_KEYS] -->

The details differ by platform:

| Platform | Columns | Timestamp example | Line endings |
| --- | --- | --- | --- |
| Windows | `timestamp`, `expression`, `result`, plus `rpn_input` | `2026-10-25T14:03:07.512345+00:00` | CRLF |
| iOS | The same | `2026-10-25T14:03:07Z` | CRLF |
| Android | The same | `2026-10-25T14:03:07.512Z` (fraction length varies) | LF |

<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_export.py [write_history_csv] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Adapters/HistoryExport.swift [formatCSV] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/adapters/HistoryExport.kt [write] -->

### Export a Plain Text History on Windows

1. In the graphical window, choose **File** > **Export History...**.
1. Select **Plain Text History (*.txt)** as the file type, choose a name and
   location, and click **Save**. From 0.2.0, the suggested name is
   `plain-text-fin-calc-history.txt`.

The file contains the entire history, oldest first. To change its layout, open
**Edit** > **Settings...** and find **Plain text export (.txt)**.
The preview shows up to five entries from your history. Click **OK** to use
these choices for future text exports, including after restarting the app.

| Option | Effect |
| --- | --- |
| **Group by date** | Add a heading when the date changes in your selected time zone. |
| **Show time for each calculation** | Add a time before each expression. Clear this and **Group by date** to export just the calculations. |
| **Time zone** | Use **Computer local time**, **UTC**, or a named zone such as **America/New_York**. The zone applies to dates as well as times. |
| **Date format** | Choose year-month-day, month/day/year, or day/month/year for headings. |
| **Time format** | Choose a 24-hour clock or a 12-hour clock with AM/PM. |
| **Include seconds** | Show the seconds recorded for each calculation. |
| **Include UTC offset** | Append the offset at the time of the calculation, such as `UTC-04:00`. This distinguishes repeated times when daylight saving time ends. |

By default, the export uses your computer's local zone, year-month-day headings,
and 24-hour times to the minute:

```text
2026-11-22
09:14  12 * 85 = 1020
09:15  1020 * 0.05 = 51
```

Results use full saved precision. Exporting an empty history creates an empty
file.

A calculation made in RPN mode is followed by a line that
starts with `RPN input:` and lists its keys, in the same form as the
`rpn_input` column described in
[Read the Exported CSV File](#read-the-exported-csv-file). The line has no
time in front of it and is included whichever layout options you choose.
Calculations made in algebraic entry have no such line:

```text
2026-11-23
09:14  3 + 4 = 7
RPN input: 3 ENTER 4 +
09:15  7 * 5 = 35
RPN input: 5 *
09:16  1 / 3 = 0.3333333333333333333333333333
```

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_export_history] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/text_export.py [TextExportSettings] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/text_tape.py [format_text_tape] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_export.py [write_history_text] -->

## Commands and Shortcuts

### Use the Windows Command Line

Run from `platform/windows/` as
`.venv/Scripts/python.exe -m plain_text_fin_calc.main` or
`.venv/Scripts/fin-calc.exe`, followed by one of these:

| Command or option | Accepted values | What it does |
| --- | --- | --- |
| (none) | None | Shows the interface menu. |
| `--gui` | None | Opens the graphical window. |
| `--tui` | None | Opens the terminal interface. |
| `--cli` | None, or a command | Alone, opens the persistent calculator prompt. With a command, runs it once. |
| `calculate EXPRESSION` | A quoted expression | Prints the result, rounded to **Decimal places**, and saves it to history. |
| `calculate --rpn LINE` | A quoted RPN line, such as `"3 4 +"` | Runs the line on an empty stack, prints the last number on the stack, rounded to **Decimal places**, and saves each calculation to history. See [Type RPN Lines on Windows](#type-rpn-lines-on-windows). |
| `history` | None | Prints saved history without changing it. |
| `--help` | None | Shows help for PlainTextFinCalc or for the command it follows. |
| `--` | Placed before an expression | Lets an expression start with a minus sign. |

Use only one of `--gui`, `--tui`, and `--cli`, and do not combine `--gui` or
`--tui` with a command. A command ends with status 0 on success and 1 when the
expression is invalid or history cannot be saved or read; it prints `Error:`
and the reason. Incorrect options end with status 2.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/app.py [select_interface, run_app] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/commands.py [calculate, history] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/application/session.py [CalculatorSession.calculate] -->

#### Use the Persistent Prompt

Start it from `platform/windows/`:

```powershell
.venv/Scripts/python.exe -m plain_text_fin_calc.main --cli
```

Enter expressions directly, without quotes or the `calculate` command:

```text
fin-calc> 125 * 1.08
135
fin-calc> 135 / 12
11.25
fin-calc> history
125 * 1.08 = 135
135 / 12 = 11.25
fin-calc> exit
```

The example assumes empty history and full-precision display. Each successful
calculation is saved immediately. Results and `history` use the display
settings; saved results retain full precision. Negative
expressions need no `--` prefix here.

Type `config` to show current settings and allowed values. To change a setting:

```text
fin-calc> config decimal_places 4
fin-calc> config decimal_places full
fin-calc> config max_history_entries 500
fin-calc> config max_history_entries unlimited
fin-calc> config commas_in_numbers off
fin-calc> config theme light
fin-calc> config input_mode rpn
fin-calc rpn> config input_mode algebraic
```

Decimal places accepts 0 through 6 or `full`. It changes displayed results
and history immediately, while calculations and saved results keep full
precision. Input mode accepts `algebraic` or `rpn`; another
value shows `Error: Input mode must be one of: algebraic, rpn.` It takes
effect on the next line, changes the prompt to `fin-calc rpn>` in RPN mode,
and clears the stack; see
[Type RPN Lines on Windows](#type-rpn-lines-on-windows). Commas in numbers (in
0.2.0 and later) accepts `on` or `off` and affects the graphical and terminal
interfaces; the command line's own output stays plain. History limits
accept 1 through 10,000 or `unlimited` and take
effect on the next calculation or restart. A limit that would discard older
entries asks for confirmation; pressing **Enter** keeps the previous setting.
Theme accepts `system`, `light`, or `dark` and affects the graphical
interface, not the console window. Restart another running interface to load
changed settings.
Changes persist automatically; invalid values or failed saves leave the active
settings unchanged. `config` is a prompt command, not a one-shot CLI command.

Use `help` to see supported syntax and commands. Blank lines are ignored.
Invalid expressions and failed saves print `Error:` and keep the prompt open so
you can try again. Type `exit` or `quit`, press **Ctrl+C**, or end input to
leave with status 0. On Windows, **Ctrl+Z** followed by **Enter** ends input.
Redirected input is read one line at a time until it ends; use the one-shot
`calculate` command when a script needs a nonzero status for a failed
calculation.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/repl.py [run_repl, _read_expressions] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/commands.py [show_history] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/settings/commands.py [show_settings, run_config] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/settings/values.py [parse_setting] -->

### Use Menu Commands

Menu commands have no keyboard shortcuts. A dash means the platform does not
have the command.

| What it does | Windows graphical window | iOS | Android |
| --- | --- | --- | --- |
| Save history to a CSV file | **File** > **Export History...** | **History** > **Export CSV** | **History** > **Export CSV** |
| Remove all saved history after confirmation | **File** > **Clear History**, or right-click the history | **History** > **Clear History** | **History** > **Clear History** |
| Open the settings | **Edit** > **Settings...** | The **Settings** button | The **Settings** button |
| Show the version | **Help** > **About...** | **Settings** > **About** | **Settings** > **About** |
| List keyboard keys | **Help** > **Keyboard Shortcuts** | — | — |
| Send a bug report or feature request | **Help** > **Send Feedback...**, or **Edit** > **Settings...** > **Send Feedback...** | **Settings** > **Send Feedback** | **Settings** > **Send Feedback** |
| Open the privacy policy | **Help** > **About...** > **Privacy Policy** | **Settings** > **About** > **Privacy Policy** | **Settings** > **About** > **Privacy Policy** |
| Open the website, terms of service, or user manual | **Help** > **About...** | **Settings** > **About** | **Settings** > **About** |
| Place a history result in the expression | Click the line | Tap the line, or touch and hold it and choose **Use Result** | Tap the line |
| Copy a full-precision history result | — | Touch and hold the line and choose **Copy Result** | — |
| Copy the number on the display, without commas (in development) | — | Touch and hold the display and choose **Copy** | Touch and hold the display and choose **Copy** |
| Close the program | **File** > **Exit** | — | — |

On iOS and Android, **Send Feedback** opens a screen with **Report a Bug**,
**Request a Feature**, and **Use the Web Form**. **Report a Bug** and
**Request a Feature** open your email app with a message to
`feedback@plaintxtoffice.com`. The subject is `PlainTextFinCalc bug report` or
`PlainTextFinCalc feature request`, followed by `(iOS)` or `(Android)`. The
message ends with the app version and build, the iOS or Android version, and
the device model, which you can delete before sending.

If no email app is set up, the app says so and shows the address. **Use the Web
Form** opens `https://plaintxtoffice.com/feedback/` in a browser. Your
calculations are never included.

On Windows, **Help** > **Send Feedback...** opens a dialog
with **Report a Bug**, **Request a Feature**, and **Use the Web Form**.
**Report a Bug** and **Request a Feature** open your email app with a message to
`feedback@plaintxtoffice.com`. The subject is
`PlainTextFinCalc bug report (Windows)` or
`PlainTextFinCalc feature request (Windows)`. The message ends with the app
version, Windows version and build, processor type, and Qt version, which you
can delete before sending. **Use the Web Form** opens
`https://plaintxtoffice.com/feedback/` in your browser. If no email app or
browser opens, the dialog stays open and suggests the other option. Nothing is
sent unless you send it.

**Privacy Policy** opens
`https://plaintxtoffice.com/apps/plain-text-fin-calc/privacy/` in a browser, or
shows the address if no browser is available. On Windows, press **Alt+F**,
**Alt+E**, or **Alt+H** to open the **File**, **Edit**, or **Help** menu.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/menus/menu_bar.py [build_menu_bar] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/tape.py [TapeView.contextMenuEvent, TapeView._on_item_clicked] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.toolbarContent] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/SettingsView.swift [SettingsView.body] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/TapeView.swift [TapeView.row] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/feedback.py [FeedbackDialog, feedback_subject, system_summary] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Links.swift [Feedback.subject, Feedback.details] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [showHistoryMenu, openSettings, openFeedback] -->

### Use Keyboard Shortcuts

The Windows graphical window and iOS with a hardware keyboard share these
keys:

| Key | What it does |
| --- | --- |
| **0**–**9**, **.**, **+**, **-**, **\***, **/**, **^**, **(**, **)** | Enters that key. |
| **L** | Enters `log`. |
| **Enter** or **Return** (Windows), **Return** (iOS) | Evaluates the expression. On iOS, **=** and the number pad's **Enter** do too (in development). |
| **Esc** | Clears the expression. |
| **Backspace** (Windows), **Delete** (iOS) | Deletes the last character. On iOS, hold **Delete** to keep deleting (in development). |

In the Windows terminal interface, **Enter** calculates and saves the entry,
**Esc** clears the entry field, and **Ctrl+Q** quits. The **±** key has no
keyboard shortcut. PlainTextFinCalc for Android has no keyboard shortcuts.

On iPad, iOS 1.0.0 may ignore a hardware keyboard until you select the number on
the display. A fix is in development.

In RPN mode on iOS, **Return** is **ENTER**, **Esc** is
**C**, and **Delete** is **⌫**. The digit, **.**, operator, and **L** keys
work as their keypad keys, and **(** and **)** do nothing.

In RPN mode in the Windows graphical window, the keys are:

| Key | What it does in RPN mode |
| --- | --- |
| **0**–**9**, **.**, **+**, **-**, **\***, **/**, **^** | Works as that keypad key. |
| **L** | Works as **log**. |
| **Enter** or **Return** | Works as **ENTER**. |
| **S** | Works as **x↔y**. |
| **D** | Works as **DROP**. |
| **Esc** | Works as **C**. |
| **Backspace** | Works as **←**. |
| **(**, **)** | Shows `Invalid input:` and the key. |

**Help** > **Keyboard Shortcuts** lists the keys of the current input mode.
In the Windows terminal interface in RPN mode, **Enter** runs the line and
**Esc** clears the entry field and keeps the stack.

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/keypad.py [KeypadView.map_key_press] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/help_dialogs.py [RPN_SHORTCUTS_TEXT, show_shortcuts] -->

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow.keyPressEvent] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/keypad.py [KEY_MAP] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/dialogs/help_dialogs.py [SHORTCUTS_TEXT] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp.BINDINGS, CalculatorApp.on_input_submitted] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.pressHardwareKey] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt -->

## Your Data Files

PlainTextFinCalc saves your history and settings automatically. Each platform
keeps its own files, and the location cannot be changed.

### Find Your Data Files

| Platform | Where history and settings are saved | Edit by hand |
| --- | --- | --- |
| Windows | `data/history.json` and `data/settings.json` in the data folder below | Yes; see [Edit the Windows Data Files](#edit-the-windows-data-files) |
| iOS | `history.json` and `settings.json` in a `FinCalc` folder in the app's private storage, not shown in the Files app | No |
| Android | One private file, `calculator.json` | No |

On iOS and Android, use [Export History to CSV](#export-history-to-csv) to keep
a copy of your history. On Android, uninstalling the app or clearing its data
removes your history and settings, and Android backup and device transfer are
turned off for this app.

<!-- Verified from: platform/ios/PlainTextFinCalc/Config/PathHandler.swift [PathHandler] -->
<!-- Verified from: platform/ios/PlainTextFinCalc.xcodeproj/project.pbxproj -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [CalculatorModel.init] -->
<!-- Verified from: platform/android/app/src/main/AndroidManifest.xml [android:allowBackup] -->
<!-- Verified from: platform/android/app/src/main/res/xml/data_extraction_rules.xml -->

#### Data Files on Windows

| File or folder | Purpose |
| --- | --- |
| `data/history.json` | Saved history. |
| `data/settings.json` | Saved settings. |
| `exports/` | Suggested folder for CSV and plain text exports. |
| `logs/` | Log files for troubleshooting. |

These are inside a data folder that depends on how you run PlainTextFinCalc:

| How you run PlainTextFinCalc | Data folder |
| --- | --- |
| From the project folder | `platform/windows/` |
| Installed from GitHub | `%LOCALAPPDATA%/fin-calc/` |
| Installed from the Microsoft Store | `%LOCALAPPDATA%/Packages/PlainTxtOffice.PlainTextFinCalc_q290q21jphdht/LocalCache/Local/fin-calc/` |

Builds before 2026-10-28 used `%LOCALAPPDATA%/Fin Calc/`. The program renames
that folder to the new name on first launch when the new folder does not exist
yet.

The graphical window, terminal interface, and command line of one copy share
the same files. Windows deletes the Microsoft Store copy's folder when you
uninstall that copy, so export your history first if you want to keep it.

<!-- Verified from: platform/windows/plain_text_fin_calc/config/path_handler.py [ROOT_DIR, DATA_DIR, HISTORY_FILE, SETTINGS_FILE, EXPORTS_DIR, LOGS_DIR, USER_DATA_DIR] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/config/storage.py [select_storage] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/application/session.py [load_session] -->

### Edit the Windows Data Files

You can edit the Windows data files in a text editor. Close every
PlainTextFinCalc window first, because PlainTextFinCalc rewrites the files as
you use it, and keep a copy in case of a mistake. If a file cannot be read,
PlainTextFinCalc starts with empty history or default settings and overwrites
the file at the next save.

<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_store.py [load_history, write_history] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/settings_store.py [load_settings, write_settings] -->

`settings.json` is a JSON object:

```json
{
  "decimal_places": null,
  "theme": "system",
  "max_history_entries": 1000,
  "text_tape": {
    "date_headings": true,
    "entry_times": true,
    "time_zone": "local",
    "date_format": "YYYY-MM-DD",
    "twelve_hour": false,
    "seconds": false,
    "utc_offset": false
  },
  "input_mode": "algebraic",
  "commas_in_numbers": true
}
```

| Field | Required | What to enter |
| --- | --- | --- |
| `decimal_places` | No | `null` for full precision, or a whole number from 0 to 6. Larger numbers are treated as 6; other values mean full precision. |
| `theme` | No | `"system"`, `"light"`, or `"dark"`. A missing or other value means system, which follows Windows. |
| `max_history_entries` | No | `null` for unlimited, or a whole number from 1 to 10,000. Larger numbers are treated as 10,000; a missing or other value means 1,000. |
| `text_tape` | No | The example shows the defaults. Use `local`, `UTC`, or a named time zone. Supported date formats are `YYYY-MM-DD`, `MM/DD/YYYY`, and `DD/MM/YYYY`. Each missing or invalid option uses its own default. |
| `input_mode` | No | `"algebraic"` or `"rpn"`. A missing or other value means algebraic. |
| `commas_in_numbers` | No | `true` or `false`, in 0.2.0 and later. A missing or other value means `true`. |

<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/settings_store.py [load_settings, _read_optional_bounded_int, _read_history_cap, _read_theme, _read_input_mode] -->

`history.json` is a JSON list with one object per calculation, oldest first:

```json
[
  {
    "expression": "0.1 + 0.2",
    "result": "0.3",
    "timestamp": "2026-10-25T14:03:07.512345+00:00"
  }
]
```

| Field | Required | What to enter |
| --- | --- | --- |
| `expression` | Yes | The expression text shown in the history. |
| `result` | Yes | The result as text. |
| `timestamp` | Yes | An ISO 8601 date and time. |
| `rpn_input` | No | The keys of a calculation made in RPN mode, such as `"3 ENTER 4 +"`. It is saved only for those calculations; leave it out for others. |

If any entry is missing a required field or has an unreadable timestamp,
PlainTextFinCalc ignores the whole file and starts with empty history. An
`rpn_input` value that is not text is ignored.

<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_store.py [_load_entries, _read_rpn_input, write_history] -->

### Find Windows Log Files

PlainTextFinCalc for Windows writes a log to the `logs/` folder in its data
folder. The log file is named after the data folder, such as `windows.log` when
running from the project folder. Each log file is limited to about 1 MB, and up
to three older copies are kept. The iOS and Android apps do not create log files
you can open.

<!-- Verified from: platform/windows/plain_text_fin_calc/config/logging/log_config.py [configure_logging, MAX_LOG_BYTES, LOG_BACKUP_COUNT] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Adapters/HistoryStore.swift [HistoryStore.logger] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [CalculatorModel] -->

## Troubleshooting

| Symptom | Likely Cause | Resolution |
| --- | --- | --- |
| Windows prints `Choose --gui, --tui, --cli, or a command; use --help for usage.` | Input does not come from the keyboard, so the interface menu cannot be shown. | Add `--gui`, `--tui`, `--cli`, or a command. |
| Windows prints `Use only one of --gui, --tui, or --cli.` | More than one interface option was given. | Give only one. |
| Windows prints `GUI/TUI launch flags cannot be combined with CLI commands.` | `--gui` or `--tui` was used with `calculate` or `history`. | Remove the option, or use `--cli`. |
| Windows prints `Unable to start calculator:` | The data folder cannot be created or written. | Make sure the data folder in [Data Files on Windows](#data-files-on-windows) is writable. |
| An expression starting with `-` is treated as an option on the Windows command line | The minus sign looks like an option. | Put `--` before the expression, as in `calculate -- "-2 ^ 2"`. |
| `Invalid input at character` appears | A typed expression contains an unsupported character, such as `x` or `,`. | Use only numbers, `+`, `-`, `*`, `/`, `^`, parentheses, and `log`. |
| `Invalid input:` and a key appear | The key does not fit at that point in the expression. | See [Enter and Evaluate an Expression](#enter-and-evaluate-an-expression). |
| `Too few operands` appears in RPN mode | The key or operator needs more numbers than the stack holds. | Enter the missing number first. See [Calculate in RPN Mode](#calculate-in-rpn-mode). |
| The **=**, **(**, and **)** keys are missing | **Input mode** is set to **RPN (reverse Polish notation)**. | Use RPN entry, or set **Input mode** to **Algebraic** in the settings. |
| An expression such as `3 + 4` or `3+4` typed in the Windows terminal interface or at the prompt shows `Too few operands` or `Invalid input:` | **Input mode** is set to RPN, so the line is read as RPN. The prompt then reads `fin-calc rpn>`. | Type an RPN line such as `3 4 +`, or switch back: type `config input_mode algebraic` at the prompt, or change **Input mode** in the graphical window and restart the terminal interface. |
| `Result out of range` appears | The result is too large or too small for the platform. | See [Understand Precision and Limits](#understand-precision-and-limits). |
| Saved history is empty after starting | The history file could not be read. | On Windows, check `data/history.json` against [Edit the Windows Data Files](#edit-the-windows-data-files) before your next calculation overwrites it. |
| Settings returned to their defaults | The settings file was missing or had invalid values. | Choose your settings again. |
| Android shows `Could not load saved history and settings. Defaults are in use.` | The saved file could not be read. | Choose your settings again. Saved history could not be recovered by the app. |
| Android shows `Could not save. Your previous history is unchanged.` | The device could not save the change. | Free up storage and try again. |
| Android shows `Could not export history. Choose another location and try again.` | The chosen location cannot be written. | Choose another folder or storage provider. |
| iOS shows `History could not be saved` or `Settings could not be saved` | The device could not save the change. | Free up storage and try again. |
| Windows status bar shows `Export failed:` | The chosen location cannot be written. | Choose a writable folder. |
| Windows status bar shows `Saving history failed:` | The history file could not be written. | Free up storage or check that the data folder is writable, then make another calculation. |
| iOS **Export CSV** or **Clear History** is unavailable | The history is empty. | Make a calculation first. |
| The Android **History** or **Settings** button does nothing | Saved data is still loading. | Wait until `Loading…` disappears. |
| Older calculations disappeared | The history limit was reached or lowered. | Raise the maximum history entries or choose **Unlimited**. |

<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/launch.py [choose_interface] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/app.py [select_interface] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/commands.py [calculate] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/parsing.py [parse_expression] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/history_store.py [load_history] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/adapters/settings_store.py [load_settings] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/root_window.py [RootWindow._on_export_history] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Application/CalculatorSession.swift [writeHistory, applySettings] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/RootView.swift [RootView.toolbarContent] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [CalculatorModel.init, submit] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorSession.kt [calculate] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/Formatting.kt [formatResult] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/MainActivity.kt [showHistoryMenu, openSettings, openFeedback] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/RpnStack.swift [tooFewOperands] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [needing] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/KeypadView.kt [KeypadView] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [RpnStack._require, run_line] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/views/keypad.py [RPN_KEYS] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/repl.py [_RPN_PROMPT, _run_calculation] -->

## FAQ

### Why does 0.1 + 0.2 give exactly 0.3?

PlainTextFinCalc calculates with decimal numbers rather than binary floating
point, so decimal fractions are exact.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/evaluator.py [evaluate] -->
<!-- Verified from: platform/android/app/src/test/resources/python-reference.json -->

### Why does -2 ^ 2 give 4?

A leading minus sign belongs to its number, so `-2 ^ 2` means `(-2) ^ 2`. To
get `-4`, enter `0 - 2 ^ 2`.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/evaluator.py [module docstring] -->

### Does the Decimal places setting change my saved results?

No. It only rounds what you see. Saved, reused, copied, and exported results
keep their full precision.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [format_result] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Views/TapeView.swift [TapeView.row] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/Formatting.kt [formatResult] -->

### Is my history shared between devices or platforms?

No. Each device keeps its own history and settings. Export a CSV file to move
a record of your calculations elsewhere.

<!-- Verified from: platform/windows/plain_text_fin_calc/config/path_handler.py [HISTORY_FILE] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Config/PathHandler.swift [PathHandler] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/application/CalculatorModel.kt [CalculatorModel.init] -->

### Can I undo Clear History?

No. Export your history first if you might need it.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/history.py [History.clear_all] -->

### Can I change settings from the Windows terminal interface or command line?

From the `fin-calc>` prompt, yes: use `config`, as described in
[Use the Persistent Prompt](#use-the-persistent-prompt). The terminal
interface and one-shot commands cannot change settings; use **Edit** >
**Settings...** in the graphical window, or edit `settings.json` while Fin
Calc is closed. The terminal interface and command line use the new settings
the next time they start.

<!-- Verified from: platform/windows/plain_text_fin_calc/application/session.py [load_session] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/cli/repl.py [run_repl] -->

### Why does the same logarithm differ in its last digit on another platform?

Each platform computes logarithms and fractional powers its own way, so the
28th digit can differ.

<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/DecimalMath.swift [DecimalMath] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/DecimalMath.kt [ln, exp] -->

### Do RPN mode and algebraic entry give the same results?

Yes. On the same device, both use the same decimal arithmetic, so a
calculation made in RPN mode gives the same full-precision result as the same
calculation in algebraic entry. RPN mode is in Android 0.5.0 and later, in
iOS 1.0.0, and in Windows 0.1.1 and later.

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/rpn_stack.py [result_string] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/Domains/Calc/RpnStack.swift [RpnStack] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [resultString] -->

## Feedback

Send bug reports and feature requests to
[feedback@plaintxtoffice.com](mailto:feedback@plaintxtoffice.com) or through the
[feedback form](https://plaintxtoffice.com/feedback/). Each app also has a
**Send Feedback** screen that prepares an email or opens a form on the website:

| Platform | How to open feedback |
| --- | --- |
| Android | Choose **Settings** > **Send Feedback** or **Settings** > **About** > **Send Feedback**. |
| iOS (not released) | Choose **Settings** > **Send Feedback** or **Settings** > **About** > **Send Feedback**. |
| Windows | In the graphical window, choose **Help** > **Send Feedback...**, **Edit** > **Settings...** > **Send Feedback...**, or **Help** > **About...** > **Send Feedback...**. The terminal interface and command line have no feedback screen. |

See [Use Menu Commands](#use-menu-commands) for what the prepared email
contains.

<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/ui/Links.kt [FEEDBACK_EMAIL, FEEDBACK_FORM_URL] -->
<!-- Verified from: platform/ios/PlainTextFinCalc/UI/Links.swift [Links.feedbackEmail, Links.feedbackForm] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/gui/feedback.py [FEEDBACK_ADDRESS, CONTACT_URL] -->

## Glossary

- **Algebraic entry**: entering a whole expression, such as `3 + 4`, and
  then **=**.
- **CSV**: comma-separated values, a text file format that spreadsheet
  programs can open.
- **Decimal places**: the number of digits shown after the decimal point.
- **Expression**: the calculation you are entering, such as `2 + 3`.
- **Full precision**: showing a result with all of its calculated digits.
- **Graphical window**: the Windows interface with menus, the history, and a
  clickable keypad.
- **History**: the list of saved calculations.
- **History entry**: one saved calculation, with its expression, result, and
  time.
- **History limit**: the maximum number of calculations PlainTextFinCalc
 keeps.
- **RPN (reverse Polish notation)**: entering the numbers first and the
  operator after them, as in `3 ENTER 4 +`.
- **Rounding half to even**: rounding a value exactly halfway between two
  choices to the one with an even last digit.
- **Rounding half up**: rounding a value exactly halfway between two choices
  away from zero, so `2.345` becomes `2.35` and `-2.345` becomes `-2.35`.
- **Scientific notation**: writing a number as digits and a power of ten,
  such as `1E+3` for 1,000 or `1E-7` for 0.0000001.
- **Significant digits**: the digits of a number from its first nonzero
  digit.
- **Stack**: in RPN mode, the list of up to four numbers waiting to be used.
  X is the last number and Y the one before it.
- **Terminal interface**: the Windows interface that runs inside a terminal
  window.
- **X and Y**: the last two numbers on the RPN stack; see
  [About X and Y](#about-x-and-y).

<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/history.py [HistoryEntry] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/domains/calc/formatting.py [format_result] -->
<!-- Verified from: platform/windows/plain_text_fin_calc/ui/tui/app.py [CalculatorApp] -->
<!-- Verified from: platform/android/app/src/main/java/com/plaintxtoffice/fincalc/domains/calc/RpnStack.kt [RpnStack] -->
