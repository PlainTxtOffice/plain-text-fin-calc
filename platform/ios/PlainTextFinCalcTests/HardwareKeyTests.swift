@testable import PlainTextFinCalc
import Testing
import UIKit

/// Hardware keyboard keys and the UIKit view that takes them.
/// Serialized: the window tests change which window is key.
@MainActor
@Suite(.serialized)
struct HardwareKeyTests {
    private func action(
        _ characters: String,
        special: HardwareKeyMap.SpecialKey? = nil,
        commandOrControl: Bool = false,
        rpn: Bool = false,
    ) -> HardwareKeyAction? {
        HardwareKeyMap.action(
            characters: characters, special: special,
            hasCommandOrControl: commandOrControl, isRPN: rpn,
        )
    }

    @Test(arguments: ["0", "1", "5", "9", ".", "+", "-", "*", "/", "^", "(", ")"])
    func keypadCharactersEnterThemselves(character: String) {
        #expect(action(character) == .symbol(character))
    }

    @Test func letterLEntersLog() {
        #expect(action("l") == .symbol("log"))
        #expect(action("L") == .symbol("log"))
    }

    @Test func returnEnterAndEqualsEvaluate() {
        #expect(action("\r", special: .returnKey) == .evaluate)
        #expect(action("\r", special: .keypadEnter) == .evaluate)
        #expect(action("=") == .evaluate)
    }

    @Test func escapeClearsAndDeleteDeletes() {
        #expect(action("UIKeyInputEscape", special: .escape) == .clear)
        #expect(action("\u{8}", special: .delete) == .backspace)
    }

    @Test func returnEscapeAndDeleteAreAlsoKnownByTheirText() {
        #expect(action("\r") == .evaluate)
        #expect(action("\n") == .evaluate)
        #expect(action(UIKeyCommand.inputEscape) == .clear)
        #expect(action("\u{1B}") == .clear)
        #expect(action("\u{8}") == .backspace)
        #expect(action("\u{7F}") == .backspace)
    }

    @Test func rpnModePassesOnParentheses() {
        #expect(action("(", rpn: true) == nil)
        #expect(action(")", rpn: true) == nil)
        #expect(action("7", rpn: true) == .symbol("7"))
        #expect(action("\r", special: .returnKey, rpn: true) == .evaluate)
    }

    @Test(arguments: ["\t", " ", "a", "x", "UIKeyInputUpArrow", ",", ""])
    func otherKeysArePassedOn(characters: String) {
        #expect(action(characters) == nil)
    }

    @Test func commandAndControlShortcutsArePassedOn() {
        #expect(action("c", commandOrControl: true) == nil)
        #expect(action("1", commandOrControl: true) == nil)
        #expect(action("\r", special: .returnKey, commandOrControl: true) == nil)
    }

    @Test func specialKeysAreFoundByPosition() {
        #expect(HardwareKeyMap.special(for: .keyboardReturnOrEnter) == .returnKey)
        #expect(HardwareKeyMap.special(for: .keypadEnter) == .keypadEnter)
        #expect(HardwareKeyMap.special(for: .keyboardEscape) == .escape)
        #expect(HardwareKeyMap.special(for: .keyboardDeleteOrBackspace) == .delete)
        #expect(HardwareKeyMap.special(for: .keyboardTab) == nil)
    }

    /// Fresh key window holding a catcher, as the app's root screen does.
    private func windowWithCatcher() throws -> (UIWindow, HardwareKeyCatcherView) {
        let scene = try #require(
            UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first,
        )
        let window = UIWindow(windowScene: scene)
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        let catcher = HardwareKeyCatcherView()
        root.view.addSubview(catcher)
        return (window, catcher)
    }

    @Test func catcherTakesTheKeysWhenItJoinsTheKeyWindow() throws {
        let (window, catcher) = try windowWithCatcher()
        defer { window.isHidden = true }
        #expect(catcher.isFirstResponder)
        #expect(!(catcher is UIKeyInput), "A UIKeyInput view would bring up the on-screen keyboard")
    }

    @Test func catcherLeavesTextFieldsAloneAndTakesTheKeysBackAfter() throws {
        let (window, catcher) = try windowWithCatcher()
        defer { window.isHidden = true }
        let field = UITextField()
        window.rootViewController?.view.addSubview(field)
        field.becomeFirstResponder()
        catcher.claimKeys()
        #expect(field.isFirstResponder)
        #expect(!catcher.isFirstResponder)
        field.resignFirstResponder()
        catcher.claimKeys()
        #expect(catcher.isFirstResponder)
    }

    @Test func catcherTakesTheKeysBackWhenNothingHoldsThem() throws {
        let (window, catcher) = try windowWithCatcher()
        defer { window.isHidden = true }
        _ = catcher.resignFirstResponder()
        #expect(!catcher.isFirstResponder)
        catcher.claimKeys()
        #expect(catcher.isFirstResponder)
    }

    @Test func catcherInAWindowThatIsNotKeyLeavesTheKeys() throws {
        let (window, catcher) = try windowWithCatcher()
        defer { window.isHidden = true }
        _ = catcher.resignFirstResponder()
        let other = UIWindow(windowScene: try #require(window.windowScene))
        other.rootViewController = UIViewController()
        other.makeKeyAndVisible()
        defer { other.isHidden = true }
        catcher.claimKeys()
        #expect(!catcher.isFirstResponder)
    }
}
