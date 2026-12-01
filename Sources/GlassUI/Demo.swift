import Foundation
import UIKit

/// True when the app was started with `-demo YES`, as the screenshot tests do.
public func isDemo() -> Bool {
    UserDefaults.standard.bool(forKey: "demo")
}

/// The interface style the screenshot tests ask for with `-demoScheme light` or `dark`. Unspecified outside demo mode.
public func demoStyle() -> UIUserInterfaceStyle {
    guard isDemo() else { return .unspecified }
    switch UserDefaults.standard.string(forKey: "demoScheme") {
    case "dark": return .dark
    case "light": return .light
    default: return .unspecified
    }
}
