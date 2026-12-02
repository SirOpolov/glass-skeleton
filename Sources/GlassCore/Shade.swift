import Foundation

/// A colour for light and dark mode as "#RRGGBB" strings.
public struct Shade: Hashable, Codable, Sendable {
    public var light: String
    public var dark: String

    public init(light: String, dark: String) {
        self.light = light
        self.dark = dark
    }

    /// The same colour in light and dark mode.
    public init(_ hex: String) {
        self.init(light: hex, dark: hex)
    }
}

/// The red, green and blue parts of "#RRGGBB" or "RRGGBB" from 0 to 1, nil for anything else.
public func rgb(_ hex: String) -> (red: Double, green: Double, blue: Double)? {
    let clean = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
    guard clean.count == 6, let value = Int(clean, radix: 16) else { return nil }
    return (Double((value >> 16) & 255) / 255, Double((value >> 8) & 255) / 255, Double(value & 255) / 255)
}

/// "#RRGGBB" of colour parts from 0 to 1, clamped.
public func hex(red: Double, green: Double, blue: Double) -> String {
    let channel = { (value: Double) in max(0, min(255, Int((value * 255).rounded()))) }
    return String(format: "#%02X%02X%02X", channel(red), channel(green), channel(blue))
}

/// "#FFFFFF" when white has at least 3:1 contrast on the background, "#000000" otherwise.
public func contrastForeground(_ background: String) -> String {
    contrastRatio("#FFFFFF", background) >= 3 ? "#FFFFFF" : "#000000"
}

/// True for "#RRGGBB" and "RRGGBB".
public func isHex(_ text: String) -> Bool {
    rgb(text) != nil
}

/// The contrast ratio of two "#RRGGBB" colours after WCAG 2.2, from 1 to 21. AA needs 4.5 for text, 3 for large text
/// and symbols.
public func contrastRatio(_ first: String, _ second: String) -> Double {
    func luminance(_ hex: String) -> Double {
        let value = rgb(hex) ?? (0, 0, 0)
        let channel = { (part: Double) in part <= 0.04045 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4) }
        return 0.2126 * channel(value.red) + 0.7152 * channel(value.green) + 0.0722 * channel(value.blue)
    }
    let a = luminance(first)
    let b = luminance(second)
    return (max(a, b) + 0.05) / (min(a, b) + 0.05)
}
