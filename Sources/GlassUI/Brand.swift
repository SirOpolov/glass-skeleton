import SwiftUI

/// Whether people may change the accent colour of the app.
public enum AccentPolicy: Hashable, Sendable {
    /// The brand accent, always. Settings hide the accent picker.
    case fixed
    /// The brand accent until people pick one of `swatches`, a colour of their own or a hex code.
    case selectable([Shade])
}

/// The look of an app: its name, accent, optional list background, accent policy and languages.
public struct Brand: Hashable, Sendable {
    public var name: String
    public var accent: Shade
    public var background: Shade?
    public var accentPolicy: AccentPolicy
    public var languages: [String]
    public var rounded: Bool

    public init(name: String, accent: Shade = glassGreen, background: Shade? = nil, accentPolicy: AccentPolicy = .selectable(accentSwatches), languages: [String] = defaultLanguages, rounded: Bool = false) {
        self.name = name
        self.accent = accent
        self.background = background
        self.accentPolicy = accentPolicy
        self.languages = languages
        self.rounded = rounded
    }

    /// True when people may pick the accent.
    public var isSelectable: Bool {
        if case .selectable = accentPolicy {
            return true
        }
        return false
    }

    /// The swatches people pick from, empty for a fixed accent.
    public var swatches: [Shade] {
        if case .selectable(let swatches) = accentPolicy {
            return swatches
        }
        return []
    }
}

/// The default accent of glass-skeleton: a green with at least 4.5:1 contrast on white and black backgrounds.
public let glassGreen = Shade(light: "#18793F", dark: "#4CD787")

/// The accent swatches of a selectable brand, every one readable as text in light and dark mode.
public let accentSwatches = [
    glassGreen,
    Shade(light: "#0E7C86", dark: "#4FD1DB"),
    Shade(light: "#0A6FD6", dark: "#5AA9FF"),
    Shade(light: "#4F46E5", dark: "#8B93FF"),
    Shade(light: "#8E3FD8", dark: "#C08BFF"),
    Shade(light: "#C2337A", dark: "#FF7AB6"),
    Shade(light: "#D12F2F", dark: "#FF6B6B"),
    Shade(light: "#B05300", dark: "#FFA14D"),
]

/// The `UserDefaults` key of the accent people picked, a "#RRGGBB" string or empty for the brand accent.
public let accentKey = "accent"

/// The accent the app shows: the brand accent for a fixed brand or nothing stored, a swatch with its dark variant
/// when the stored hex is a swatch, the stored colour otherwise.
public func resolvedAccent(_ brand: Brand, stored: String) -> Shade {
    guard brand.isSelectable, isHex(stored) else { return brand.accent }
    return brand.swatches.first { $0.light.uppercased() == stored.uppercased() } ?? Shade(stored.uppercased())
}

extension EnvironmentValues {
    /// The brand `.glassApp` set for the whole app.
    @Entry public var brand = Brand(name: "")
}
