import SwiftUI
import GlassLock
import GlassUI

/// The brand of the Showcase: the default green, selectable, English and German.
let showcaseBrand = Brand(name: "Showcase")

@main
struct ShowcaseApp: App {
    @AppStorage(lockKey) private var lock = false

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Forms", systemImage: "list.bullet.rectangle") {
                    FormsView()
                }
                Tab("Calendar", systemImage: "calendar") {
                    CalendarView()
                }
                Tab("Mail", systemImage: "paperplane") {
                    MailView()
                }
                Tab("Settings", systemImage: "gearshape") {
                    SettingsView()
                }
            }
            .glassApp(showcaseBrand)
            .appLock(lock, brand: showcaseBrand, reason: tr("Unlock the Showcase"))
        }
    }
}
