import SwiftUI
import UIKit

/// The `UserDefaults` key of the theme: 0 follows the iPhone, 1 light, 2 dark.
public let themeKey = "theme"

/// The `UserDefaults` key of the text size: 0 follows the iPhone, 1 to 5 from small to extra large.
public let textSizeKey = "textSize"

/// The text sizes of the text size setting. Nil follows the iPhone, including the accessibility sizes.
public let textSizes: [DynamicTypeSize?] = [nil, .small, .medium, .large, .xLarge, .xxLarge]

/// The names of `textSizes` in the app language.
public func textSizeNames() -> [String] {
    [glassText("System"), glassText("Small"), glassText("Medium"), glassText("Normal"), glassText("Large"), glassText("Extra Large")]
}

/// The dynamic type range for a text size setting. The whole range for the iPhone setting, so nothing is overridden.
public func textSizeRange(_ index: Int) -> ClosedRange<DynamicTypeSize> {
    guard textSizes.indices.contains(index), let size = textSizes[index] else { return .xSmall ... .accessibility5 }
    return size ... size
}

/// The interface style of a theme setting. Demo mode can force one for screenshots.
public func interfaceStyle(_ theme: Int) -> UIUserInterfaceStyle {
    let demo = demoStyle()
    if demo != .unspecified {
        return demo
    }
    switch theme {
    case 1: return .light
    case 2: return .dark
    default: return .unspecified
    }
}

/// Sets the interface style and tint on every window, also windows of sheets, alerts and the lock screen.
/// Used instead of `preferredColorScheme`, which misses some windows and stalls UI tests.
@MainActor
public func styleWindows(_ style: UIUserInterfaceStyle, tint: UIColor) {
    for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
        for window in scene.windows {
            window.overrideUserInterfaceStyle = style
            window.tintColor = tint
        }
    }
}
