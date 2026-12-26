import Foundation

/// Turns amounts into text with about as much precision as someone can pour.
enum AmountFormat {
    static func pour(_ milliliters: Double, in system: MeasureSystem, locale: Locale = .current) -> String {
        switch system {
        case .imperial: ounces(fromML: milliliters, locale: locale)
        case .metric: self.milliliters(milliliters, locale: locale)
        }
    }

    static func ounces(fromML milliliters: Double, locale: Locale = .current) -> String {
        let value = VolumeUnit.milliliter.convert(milliliters, to: .fluidOunce)
        return number(value, decimals: value < 1 ? 2 : 1, locale) + " oz"
    }

    static func milliliters(_ value: Double, locale: Locale = .current) -> String {
        number(value, decimals: value < 10 ? 1 : 0, locale) + " mL"
    }

    /// Short text for filling in an amount field.
    static func entry(_ value: Double, locale: Locale = .current) -> String {
        let style = FloatingPointFormatStyle<Double>.number.grouping(.never).locale(locale)
        if value < 1 { return value.formatted(style.precision(.significantDigits(1...2))) }
        return value.formatted(style.precision(.fractionLength(0...(value < 100 ? 1 : 0))))
    }

    static func converted(_ value: Double, locale: Locale = .current) -> String {
        if value >= 10_000 { return number(value, decimals: 0, locale) }
        return value.formatted(.number.precision(.significantDigits(1...5)).locale(locale))
    }

    private static func number(_ value: Double, decimals: Int, _ locale: Locale) -> String {
        value.formatted(.number.precision(.fractionLength(0...decimals)).locale(locale))
    }
}

let maximumAmount = 1_000_000.0

/// Reads a typed amount. Returns nil unless it is a plain number above 0 and up to `maximumAmount`.
func parseAmount(_ text: String, locale: Locale = .current) -> Double? {
    let decimal = locale.decimalSeparator ?? "."
    let grouping = locale.groupingSeparator ?? ","
    var plain = ""
    for character in text.trimmingCharacters(in: .whitespaces) {
        if let digit = character.wholeNumberValue, (0...9).contains(digit) {
            plain += String(digit)
        } else if String(character) == decimal {
            plain += "."
        } else if String(character) != grouping {
            return nil
        }
    }
    guard let value = Double(plain), value > 0, value <= maximumAmount else { return nil }
    return value
}
