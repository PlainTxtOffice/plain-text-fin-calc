import SwiftUI

/// Shows the current expression and a status or error line.
///
/// In RPN mode the expression line is the X register, labelled X, and a
/// smaller Y register line, labelled Y, sits above it. X is the number an
/// operator works on; Y is the number before it on the stack.
struct DisplayView: View {
    let expression: String
    /// The Y register value in RPN mode, empty when it holds none; nil in
    /// algebraic mode, where the line is not shown.
    var yRegister: String? = nil
    let status: String
    let colors: ThemeColors

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            if let yRegister {
                HStack(alignment: .firstTextBaseline) {
                    registerLabel("Y")
                    Spacer(minLength: 8)
                    Text(Self.yLine(yRegister))
                        .font(.system(size: 16, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(colors.placeholderText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .truncationMode(.head)
                }
            }
            HStack(alignment: .firstTextBaseline) {
                if yRegister != nil {
                    registerLabel("X")
                    Spacer(minLength: 8)
                }
                Text(expression.isEmpty ? "0" : KeyLabels.format(expression))
                    .font(.system(size: 40, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(
                        expression.isEmpty ? colors.placeholderText
                            : colors.displayText,
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .truncationMode(.head)
                    .textSelection(.enabled)
            }
            Text(status)
                .font(.footnote)
                .foregroundStyle(colors.errorText)
                .lineLimit(2)
                .frame(minHeight: 18)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(colors.displayBackground, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            Self.accessibilityText(
                expression: expression,
                yRegister: yRegister,
                status: status,
            ),
        )
    }

    /// The Y register value: "3", or an empty line when the register is
    /// empty. Its Y label is drawn beside it.
    static func yLine(_ value: String) -> String {
        value.isEmpty ? "" : KeyLabels.format(value)
    }

    /// A register name at the start of an RPN display line.
    private func registerLabel(_ name: String) -> some View {
        Text(verbatim: name)
            .font(.system(size: 15, weight: .semibold, design: .rounded))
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
