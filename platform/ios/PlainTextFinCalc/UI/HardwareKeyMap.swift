import UIKit

/// What one hardware key press does on the calculator.
enum HardwareKeyAction: Equatable {
    case symbol(String)
    case evaluate
    case clear
    case backspace
}

/// Maps hardware keyboard presses to calculator actions. Keys it returns nil
/// for are passed on to the system, so Tab, the arrows, Space and every
/// shortcut with Command or Control keep working.
enum HardwareKeyMap {
    /// Keys recognised by position rather than by the character they type.
    enum SpecialKey {
        case returnKey
        case keypadEnter
        case escape
        case delete
    }

    /// The action for a key press.
    ///
    /// - Parameters:
    ///   - characters: The text the key types with Shift applied, so the
    ///     keyboard layout decides where `+`, `*`, `^` and the parentheses are.
    ///   - special: The key's position when it is Return, Enter, Escape or
    ///     Delete.
    ///   - hasCommandOrControl: Command or Control is held.
    ///   - isRPN: The calculator is in RPN mode, whose keypad has no
    ///     parentheses.
    static func action(
        characters: String,
        special: SpecialKey?,
        hasCommandOrControl: Bool,
        isRPN: Bool,
    ) -> HardwareKeyAction? {
        if hasCommandOrControl {
            return nil
        }
        switch special {
        case .returnKey, .keypadEnter: return .evaluate
        case .escape: return .clear
        case .delete: return .backspace
        case nil: break
        }
        // Some keyboards report these by the text they type, not the key.
        switch characters {
        case "\r", "\n": return .evaluate
        case UIKeyCommand.inputEscape, "\u{1B}": return .clear
        case UIKeyCommand.inputDelete, "\u{8}", "\u{7F}": return .backspace
        default: break
        }
        guard characters.count == 1 else {
            return nil
        }
        if characters == "=" {
            return .evaluate
        }
        if characters.lowercased() == "l" {
            return .symbol("log")
        }
        if isRPN, characters == "(" || characters == ")" {
            return nil
        }
        return "0123456789.+-*/^()".contains(characters) ? .symbol(characters) : nil
    }

    /// The special key at a key position, if it is one.
    static func special(for usage: UIKeyboardHIDUsage) -> SpecialKey? {
        switch usage {
        case .keyboardReturnOrEnter: .returnKey
        case .keypadEnter: .keypadEnter
        case .keyboardEscape: .escape
        case .keyboardDeleteOrBackspace: .delete
        default: nil
        }
    }

    /// The action for a UIKit key press.
    @MainActor
    static func action(for key: UIKey, isRPN: Bool) -> HardwareKeyAction? {
        action(
            characters: key.characters,
            special: special(for: key.keyCode),
            hasCommandOrControl: !key.modifierFlags.isDisjoint(with: [.command, .control]),
            isRPN: isRPN,
        )
    }
}
