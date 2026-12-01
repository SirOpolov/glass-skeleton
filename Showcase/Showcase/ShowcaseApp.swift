import SwiftUI
import GlassUI

@main
struct ShowcaseApp: App {
    var body: some Scene {
        WindowGroup {
            Text(verbatim: "glass-skeleton " + glassVersion)
        }
    }
}
