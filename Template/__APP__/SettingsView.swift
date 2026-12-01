import SwiftUI
import GlassUI

/// The settings of __APP__, built from the glass-skeleton sections.
struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                AppearanceSection()
                LanguageSection()
                AboutSection()
            }
            .glassBackground()
            .navigationTitle("Settings")
        }
    }
}
