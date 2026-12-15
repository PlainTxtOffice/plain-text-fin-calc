import Foundation

/// Presentation-only formatting for calculator results.
enum Formatting {
    static let maxDecimalPlaces = 6

    /// Round a result string for display without touching stored values.
    ///
    /// Halves round away from zero (half up), as on financial calculators:
    /// 2.345 shows as 2.35 and -2.345 as -2.35 at two places.
    ///
    /// - Parameters:
    ///   - value: The full-precision Decimal result as a string.
    ///   - decimalPlaces: Places to show, or nil for full precision.
    /// - Returns: The rounded string, padded with zeros to `decimalPlaces`,
    ///   or `value` unchanged when `decimalPlaces` is nil, `value` is not a
    ///   number, or the rounded value would exceed the 28-digit precision.
    static func formatResult(_ value: String, decimalPlaces: Int?) -> String {
        guard let places = decimalPlaces,
              var number = DecimalMath.parseNumber(value)
        else {
            return value
        }
        if !number.isZero
            && DecimalMath.magnitude(of: number) + 1 + places
                > DecimalMath.precision
        {
            return value
        }
        var rounded = Decimal()
        NSDecimalRound(&rounded, &number, places, .plain)
        var text = rounded.description
        guard places > 0 else { return text }
        if let dot = text.firstIndex(of: ".") {
            let shown = text.distance(from: dot, to: text.endIndex) - 1
            text += String(repeating: "0", count: places - shown)
        } else {
            text += "." + String(repeating: "0", count: places)
        }
        return text
    }

    /// Put a comma between every three digits of a number's integer part,
    /// for display only: 1234567.8901 shows as 1,234,567.8901.
    ///
    /// The app always writes "." for decimals, so the comma does not follow
    /// the device's region. The sign, the fraction digits, and a trailing
    /// "." while typing are kept. Exponent forms (1E+30) and anything that
    /// is not a plain number come back unchanged. Never parse the result
    /// back: tokens, saved data, copies, and exports stay plain.
    static func groupThousands(_ number: String) -> String {
        groupNumbers(in: number)
    }

    /// Group every plain number inside display text, such as a typed
    /// expression ("1234 + 5678") or a history row, with commas.
    ///
    /// Only runs of digits are touched; operators, spaces, and words such
    /// as "log" pass through. A number written with an exponent stays as
    /// it is.
    static func groupNumbers(in text: String) -> String {
        let characters = Array(text)
        var output = ""
        var index = 0
        while index < characters.count {
            let character = characters[index]
            guard character.isASCIIDigit || character == "." else {
                output.append(character)
                index += 1
                continue
            }
            var end = index
            while end < characters.count,
                  characters[end].isASCIIDigit || characters[end] == "."
            {
                end += 1
            }
            let number = String(characters[index..<end])
            if end < characters.count, characters[end] == "E" || characters[end] == "e" {
                // An exponent form: copy it whole, exponent included.
                var exponentEnd = end + 1
                while exponentEnd < characters.count,
                      characters[exponentEnd].isASCIIDigit
                        || characters[exponentEnd] == "+"
                        || characters[exponentEnd] == "-"
                {
                    exponentEnd += 1
                }
                output += String(characters[index..<exponentEnd])
                index = exponentEnd
                continue
            }
            output += groupPlainNumber(number)
            index = end
        }
        return output
    }

    /// Group the integer part of an unsigned run of digits and dots.
    private static func groupPlainNumber(_ number: String) -> String {
        let parts = number.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        let integerPart = Array(parts[0])
        guard integerPart.count > 3 else { return number }
        var grouped = ""
        for (position, digit) in integerPart.enumerated() {
            if position > 0, (integerPart.count - position) % 3 == 0 {
                grouped.append(",")
            }
            grouped.append(digit)
        }
        return parts.count > 1 ? grouped + "." + parts[1] : grouped
    }
}

private extension Character {
    var isASCIIDigit: Bool { ("0"..."9").contains(self) }
}
