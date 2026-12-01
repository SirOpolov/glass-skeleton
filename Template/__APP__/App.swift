import SwiftUI
import GlassUI

/// The look of __APP__: accent, accent policy and languages. Use `accentPolicy: .fixed` for a fixed brand colour.
let brand = Brand(name: "__APP__")

@main
struct __APP__App: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Home", systemImage: "house") {
                    HomeView()
                }
                Tab("Settings", systemImage: "gearshape") {
                    SettingsView()
                }
            }
            .glassApp(brand)
        }
    }
}
