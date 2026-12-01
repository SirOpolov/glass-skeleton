import Foundation

/// A typed amount as cents. Accepts a comma or a dot as decimal separator with up to two decimals, and dots,
/// commas, spaces or apostrophes as grouping: "12,50", "12.5", "1.234,56", "1,234.56", "1 000". A separator that
/// appears more than once counts as grouping. Nil for empty, negative or too large amounts.
public func parseCents(_ text: String) -> Int? {
    let cleaned = text.filter { !$0.isWhitespace && $0 != "'" && $0 != "\u{2019}" }
    guard !cleaned.isEmpty, cleaned.allSatisfy({ $0.isASCII && ($0.isNumber || $0 == "," || $0 == ".") }) else { return nil }
    var whole = cleaned
    var fraction = ""
    if let last = cleaned.lastIndex(where: { $0 == "," || $0 == "." }), cleaned.filter({ $0 == cleaned[last] }).count == 1 {
        whole = String(cleaned[..<last])
        fraction = String(cleaned[cleaned.index(after: last)...])
    }
    let digits = whole.filter { $0.isNumber }
    guard fraction.count <= 2, !digits.isEmpty || !fraction.isEmpty, digits.count <= 12 else { return nil }
    let units = Int(digits.isEmpty ? "0" : digits) ?? 0
    let cents = Int(fraction.padding(toLength: 2, withPad: "0", startingAt: 0)) ?? 0
    return units * 100 + cents
}

/// Cents as the text of an amount field with two decimals: "12,50" or "12.50". Empty for zero, so the field shows
/// its prompt.
public func amountText(_ cents: Int, separator: String = appLocale().decimalSeparator ?? ".") -> String {
    guard cents > 0 else { return "" }
    return String(cents / 100) + separator + String(format: "%02d", cents % 100)
}

/// The text of an amount field after a key press, like a cash register: only the digits count and the last two are
/// the cents, so typing 1, 2, 5, 0 gives "12,50" and deleting a digit gives "1,25". At most 14 digits.
public func shiftedAmount(_ text: String, separator: String = appLocale().decimalSeparator ?? ".") -> String {
    let digits = text.filter { $0.isASCII && $0.isNumber }.drop { $0 == "0" }
    return amountText(Int(digits.prefix(14)) ?? 0, separator: separator)
}

/// Cents as a currency amount in the app locale, like "12,50 €".
public func formatCents(_ cents: Int, currency: String, locale: Locale = appLocale()) -> String {
    (Double(cents) / 100).formatted(.currency(code: currency).locale(locale))
}

/// The symbol of a currency code in the app locale, like "€" for "EUR".
public func currencySymbol(_ currency: String, locale: Locale = appLocale()) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.locale = locale
    formatter.currencyCode = currency
    return formatter.currencySymbol ?? currency
}
