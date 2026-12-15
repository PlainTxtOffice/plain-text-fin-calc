import SwiftUI
import UIKit

/// Scrollable tape of past calculations; tapping one reuses its result.
struct TapeView: View {
    let entries: [HistoryEntry]
    var inputMode: InputMode = .algebraic
    let colors: ThemeColors
    /// A stored result as shown: rounded, with commas when they are on.
    let formatResult: (String) -> String
    /// Adds commas to the numbers of an expression when they are on.
    var showNumbers: (String) -> String = { $0 }
    let onSelect: (String) -> Void
    /// A side panel reads top to bottom, oldest first, under a "History"
    /// heading; otherwise the newest result sits at the bottom, just above
    /// the display.
    var isSidePanel = false
    @Environment(\.historyFontSizes) private var fontSizes

    var body: some View {
        VStack(spacing: 0) {
            if isSidePanel {
                Text("History")
                    .font(.system(size: CalculatorLayout.Metrics.historyHeadingSize, weight: .semibold))
                    .foregroundStyle(colors.tapeText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.top, 12)
                    .padding(.bottom, 6)
                    .accessibilityAddTraits(.isHeader)
                Divider().overlay(colors.placeholderText.opacity(0.2))
            }
            entryList
        }
        .overlay {
            if entries.isEmpty {
                Text("Results appear here. Tap one to reuse it.")
                    .font(.callout)
                    .foregroundStyle(colors.placeholderText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.tapeBackground, in: .rect(cornerRadius: 12))
    }

    private var entryList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .trailing, spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.offset) {
                        index, entry in
                        row(for: entry).id(index)
                        // Lines between rows only, not under the newest.
                        if index < entries.count - 1 {
                            Divider().overlay(
                                colors.placeholderText.opacity(0.2),
                            )
                        }
                    }
                }
                .padding(.vertical, 6)
            }
            .defaultScrollAnchor(isSidePanel ? .top : .bottom)
            .onChange(of: entries.count) { _, count in
                // A new result is the last row in both layouts; bring it
                // into view.
                guard count > 0 else { return }
                withAnimation(.easeOut(duration: 0.3)) {
                    proxy.scrollTo(count - 1, anchor: .bottom)
                }
            }
        }
    }

    /// Right-aligned like an adding-machine tape, so the digits of results
    /// line up down the column.
    private func row(for entry: HistoryEntry) -> some View {
        let expression = KeyLabels.format(showNumbers(entry.expression))
        let result = KeyLabels.format(formatResult(entry.result))
        return Button {
            onSelect(entry.result)
        } label: {
            VStack(alignment: .trailing, spacing: 2) {
                Text(expression)
                    .font(.system(size: fontSizes.expression, design: .rounded))
                    .foregroundStyle(colors.placeholderText)
                // One line, shrinking a long result to fit (never below
                // half size), so a number is never split across lines.
                Text("= \(result)")
                    .font(.system(size: fontSizes.result, design: .rounded))
                    .foregroundStyle(colors.tapeText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel("\(entry.expression) equals \(entry.result)")
        .accessibilityHint(
            inputMode == .rpn
                ? "Puts this result on the stack"
                : "Inserts this result into the expression",
        )
        .contextMenu {
            Button("Use Result", systemImage: "arrow.down.to.line") {
                onSelect(entry.result)
            }
            Button("Copy Result", systemImage: "doc.on.doc") {
                UIPasteboard.general.string = entry.result
            }
        }
    }
}
