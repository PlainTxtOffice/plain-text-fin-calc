import SwiftUI
import UIKit

/// Takes hardware keyboard presses for the calculator.
///
/// SwiftUI focus (`.focusable`, `.focused`, `.onKeyPress`) did not reach the
/// calculator on a real iPad without Full Keyboard Access: typing worked only
/// after selecting the display's text (1.0.0 build 5). This invisible UIKit
/// view becomes first responder instead. It does not adopt `UIKeyInput`, so
/// iOS never shows the on-screen keyboard for it.
struct HardwareKeyCatcher: UIViewRepresentable {
    var isRPN: Bool
    var onAction: (HardwareKeyAction) -> Void

    func makeUIView(context _: Context) -> HardwareKeyCatcherView {
        let view = HardwareKeyCatcherView()
        view.isRPN = isRPN
        view.onAction = onAction
        return view
    }

    func updateUIView(_ view: HardwareKeyCatcherView, context _: Context) {
        view.isRPN = isRPN
        view.onAction = onAction
    }
}

/// The first responder behind `HardwareKeyCatcher`.
final class HardwareKeyCatcherView: UIView {
    /// Delay before a held Delete starts repeating, and the repeat interval.
    static let repeatDelay: TimeInterval = 0.4
    static let repeatInterval: TimeInterval = 0.07
    /// How often the view checks that it still holds the keys.
    static let claimInterval: TimeInterval = 0.5

    var isRPN = false
    var onAction: (HardwareKeyAction) -> Void = { _ in }

    private var handledPresses: Set<ObjectIdentifier> = []
    private var repeatingPress: ObjectIdentifier?
    private var repeatTimer: Timer?
    private var claimTimer: Timer?
    private var observers: [NSObjectProtocol] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        accessibilityElementsHidden = true
    }

    required init?(coder _: NSCoder) {
        nil
    }

    override var canBecomeFirstResponder: Bool {
        true
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            stopWatching()
        } else {
            startWatching()
            claimKeys()
        }
    }

    override func resignFirstResponder() -> Bool {
        stopRepeating()
        return super.resignFirstResponder()
    }

    // MARK: Taking the keys

    /// Becomes first responder when this window is the active one and
    /// nothing else needs the keys: no sheet or alert is up and no text field
    /// or other text input is being edited. With two iPad windows, only the
    /// key window's calculator takes them.
    func claimKeys() {
        guard let window, window.isKeyWindow, !isFirstResponder,
              window.rootViewController?.presentedViewController == nil
        else {
            return
        }
        if let holder = Self.currentFirstResponder(), holder is UIKeyInput {
            return
        }
        becomeFirstResponder()
    }

    private func startWatching() {
        guard claimTimer == nil else {
            return
        }
        let timer = Timer(timeInterval: Self.claimInterval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.claimKeys() }
        }
        RunLoop.main.add(timer, forMode: .common)
        claimTimer = timer
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: UIScene.didActivateNotification, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.claimKeys() }
            },
            center.addObserver(forName: UIWindow.didBecomeKeyNotification, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.claimKeys() }
            },
            center.addObserver(
                forName: UIScene.willDeactivateNotification, object: nil, queue: .main,
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.stopRepeating() }
            },
        ]
    }

    private func stopWatching() {
        claimTimer?.invalidate()
        claimTimer = nil
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        stopRepeating()
    }

    /// The app's current first responder, if any view holds it.
    static func currentFirstResponder() -> UIResponder? {
        FirstResponderProbe.found = nil
        UIApplication.shared.sendAction(
            #selector(UIResponder.reportFirstResponderForKeyCatcher(_:)),
            to: nil, from: nil, for: nil,
        )
        guard let found = FirstResponderProbe.found, found is UIView, !(found is UIWindow) else {
            return nil
        }
        return found
    }

    // MARK: Key presses

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        var passedOn = Set<UIPress>()
        for press in presses {
            guard let key = press.key, let action = HardwareKeyMap.action(for: key, isRPN: isRPN) else {
                passedOn.insert(press)
                continue
            }
            handledPresses.insert(ObjectIdentifier(press))
            onAction(action)
            if action == .backspace {
                startRepeating(press)
            }
        }
        if !passedOn.isEmpty {
            super.pressesBegan(passedOn, with: event)
        }
    }

    override func pressesChanged(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        let passedOn = presses.filter { !handledPresses.contains(ObjectIdentifier($0)) }
        if !passedOn.isEmpty {
            super.pressesChanged(passedOn, with: event)
        }
    }

    override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        super.pressesEnded(finish(presses), with: event)
    }

    override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        super.pressesCancelled(finish(presses), with: event)
    }

    /// Forgets the handled presses among `presses`, stops a repeat that one
    /// of them started, and returns the rest to pass on.
    private func finish(_ presses: Set<UIPress>) -> Set<UIPress> {
        var passedOn = Set<UIPress>()
        for press in presses {
            let identifier = ObjectIdentifier(press)
            if handledPresses.remove(identifier) == nil {
                passedOn.insert(press)
            }
            if identifier == repeatingPress {
                stopRepeating()
            }
        }
        return passedOn
    }

    // MARK: Held Delete

    private func startRepeating(_ press: UIPress) {
        stopRepeating()
        repeatingPress = ObjectIdentifier(press)
        let timer = Timer(timeInterval: Self.repeatDelay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.repeatDelete() }
        }
        RunLoop.main.add(timer, forMode: .common)
        repeatTimer = timer
    }

    private func repeatDelete() {
        guard repeatingPress != nil else {
            return
        }
        let timer = Timer(timeInterval: Self.repeatInterval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else {
                    return
                }
                guard self.repeatingPress != nil, self.isFirstResponder else {
                    self.stopRepeating()
                    return
                }
                self.onAction(.backspace)
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        repeatTimer = timer
    }

    /// Stops a held Delete from repeating.
    func stopRepeating() {
        repeatTimer?.invalidate()
        repeatTimer = nil
        repeatingPress = nil
    }

    /// True while a held Delete is repeating or waiting to repeat.
    var isRepeating: Bool {
        repeatingPress != nil
    }
}

/// Holds the responder found by `currentFirstResponder()`.
@MainActor
private enum FirstResponderProbe {
    static weak var found: UIResponder?
}

extension UIResponder {
    /// Sent to the first responder by `HardwareKeyCatcherView` to find it.
    @objc fileprivate func reportFirstResponderForKeyCatcher(_: Any?) {
        FirstResponderProbe.found = self
    }
}
