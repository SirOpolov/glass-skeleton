import SwiftUI
import GlassUI

/// Settings built only from the GlassUI sections.
struct SettingsView: View {
    @State private var message: String?

    var body: some View {
        NavigationStack {
            Form {
                AppearanceSection()
                LanguageSection()
                AboutSection(links: [AboutLink("Source Code", systemImage: "chevron.left.forwardslash.chevron.right", url: URL(string: "https://github.com/SirOpolov/glass-skeleton")!)])
                DangerSection(tr("Reset Settings"), message: tr("Theme, text size, accent and language go back to their defaults.")) {
                    for key in [themeKey, textSizeKey, accentKey, languageKey] {
                        UserDefaults.standard.removeObject(forKey: key)
                    }
                    message = tr("Settings reset")
                }
            }
            .glassBackground()
            .navigationTitle("Settings")
            .toast($message)
        }
    }
}
