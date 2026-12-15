import SwiftUI
import UIKit

/// Shows the current expression and a status or error line.
///
/// In RPN mode the expression line is the X register, labelled X, and a
/// smaller Y register line, labelled Y, sits above it. X is the number an
/// operator works on; Y is the number before it on the stack.
struct DisplayView: View {
    let expression: String
    /// The same line without thousands commas: what Copy puts on the
    /// clipboard. Empty means the display shows 0.
    var plainExpression: String? = nil
    /// The Y register value in RPN mode, empty when it holds none; nil in
    /// algebraic mode, where the line is not shown.
    var yRegister: String? = nil
    let status: String
    let colors: ThemeColors
    /// Fills the height it is given, with the lines at its foot: the wide
    /// tablet layout's display box.
    var fillsHeight = false
    @Environment(\.calculatorTextScale) private var textScale

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            if let yRegister {
                HStack(alignment: .firstTextBaseline) {
                    registerLabel("Y")
                    Spacer(minLength: 8)
                    Text(Self.yLine(yRegister))
                        .font(yFont)
                        .monospacedDigit()
                        .foregroundStyle(colors.placeholderText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .truncationMode(.head)
                        .keepingFullLineHeight(of: yFont)
                }
            }
            HStack(alignment: .firstTextBaseline) {
                if yRegister != nil {
                    registerLabel("X")
                    Spacer(minLength: 8)
                }
                Text(expression.isEmpty ? "0" : KeyLabels.format(expression))
                    .font(expressionFont)
                    .monospacedDigit()
                    .foregroundStyle(
                        expression.isEmpty ? colors.placeholderText
                            : colors.displayText,
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .truncationMode(.head)
                    .keepingFullLineHeight(of: expressionFont)
            }
            Text(status)
                .font(.footnote)
                .foregroundStyle(colors.errorText)
                .lineLimit(2)
                .frame(minHeight: 18)
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: fillsHeight ? .infinity : nil,
            alignment: fillsHeight ? .bottomTrailing : .trailing,
        )
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(colors.displayBackground, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .contextMenu {
            Button("Copy", systemImage: "doc.on.doc") { copyLine() }
        }
        .accessibilityIdentifier("display")
        .accessibilityAction(named: "Copy") { copyLine() }
        .accessibilityLabel(
            Self.accessibilityText(
                expression: expression,
                yRegister: yRegister,
                status: status,
            ),
        )
    }

    private var expressionFont: Font {
        .system(size: 40 * textScale, weight: .light, design: .rounded)
    }

    private var yFont: Font {
        .system(size: 16 * textScale, design: .rounded)
    }

    /// The text Copy puts on the clipboard: the plain line, never with
    /// thousands commas, so spreadsheets and other apps read the number.
    static func copyText(plain: String) -> String {
        plain.isEmpty ? "0" : plain
    }

    private func copyLine() {
        UIPasteboard.general.string = Self.copyText(plain: plainExpression ?? expression)
    }

    /// The Y register value: "3", or an empty line when the register is
    /// empty. Its Y label is drawn beside it.
    static func yLine(_ value: String) -> String {
        value.isEmpty ? "" : KeyLabels.format(value)
    }

    /// A register name at the start of an RPN display line.
    private func registerLabel(_ name: String) -> some View {
        Text(verbatim: name)
            .font(.system(size: 15 * textScale, weight: .semibold, design: .rounded))
            .foregroundStyle(colors.placeholderText)
            .accessibilityHidden(true)
    }

    /// The spoken summary of the display. RPN mode names both registers.
    static func accessibilityText(
        expression: String,
        yRegister: String?,
        status: String,
    ) -> String {
        guard let yRegister else {
            return status.isEmpty ? expression : "\(expression). \(status)"
        }
        let xText = expression.isEmpty ? "0" : expression
        let yText = yRegister.isEmpty ? "empty" : yRegister
        let registers = "X \(xText). Y \(yText)."
        return status.isEmpty ? registers : "\(registers) \(status)"
    }
}

private extension View {
    /// Keeps the line as tall as one full-size line of `font`, however far
    /// `minimumScaleFactor` shrinks the text, so a long entry never changes
    /// the display's height or moves the keypad (the owner's decision,
    /// 2026-12-14).
    func keepingFullLineHeight(of font: Font) -> some View {
        ZStack(alignment: .trailing) {
            Text(verbatim: "0").font(font).hidden().accessibilityHidden(true)
            self
        }
        // A tight layout must not squeeze the line below that height either.
        .fixedSize(horizontal: false, vertical: true)
    }
}
