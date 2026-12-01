import SwiftUI
import GlassUI

/// The brand of the Showcase: the default green, selectable, English and German.
let showcaseBrand = Brand(name: "Showcase")

@main
struct ShowcaseApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Forms", systemImage: "list.bullet.rectangle") {
                    FormsView()
                }
                Tab("Calendar", systemImage: "calendar") {
                    CalendarView()
                }
                Tab("Settings", systemImage: "gearshape") {
                    SettingsView()
                }
            }
            .glassApp(showcaseBrand)
        }
    }
}
