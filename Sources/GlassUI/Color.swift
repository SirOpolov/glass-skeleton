import SwiftUI
import UIKit

extension Shade {
    /// The SwiftUI colour that switches between `light` and `dark` with the interface style.
    public var color: Color {
        Color(uiColor: uiColor)
    }

    /// The UIKit colour that switches between `light` and `dark` with the interface style.
    public var uiColor: UIColor {
        let lightColor = GlassUI.uiColor(light)
        let darkColor = GlassUI.uiColor(dark)
        return UIColor { $0.userInterfaceStyle == .dark ? darkColor : lightColor }
    }
}

/// The UIKit colour of "#RRGGBB", black for anything else.
public func uiColor(_ hex: String) -> UIColor {
    let value = rgb(hex) ?? (0, 0, 0)
    return UIColor(red: value.red, green: value.green, blue: value.blue, alpha: 1)
}

/// "#RRGGBB" of a colour in light mode.
public func hexString(_ color: Color) -> String {
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0
    var alpha: CGFloat = 0
    UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return hex(red: red, green: green, blue: blue)
}

extension Color {
    /// Cards, tiles and cells on a grouped background.
    public static let card = Color(uiColor: .secondarySystemGroupedBackground)
}
