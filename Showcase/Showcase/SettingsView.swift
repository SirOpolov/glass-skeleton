import SwiftUI
import GlassExport
import GlassLock
import GlassUI

/// Settings built only from the GlassUI sections.
struct SettingsView: View {
    @AppStorage(lockKey) private var lock = false
    @State private var message: String?
    @State private var exporting = false

    var body: some View {
        NavigationStack {
            Form {
                AppearanceSection()
                LanguageSection()
                Section {
                    Toggle(isOn: $lock) {
                        SettingsLabel("App Lock", systemImage: "lock.fill", color: .indigo)
                    }
                    .disabled(!canLock())
                } footer: {
                    Text(verbatim: lockName())
                }
                Section {
                    Button {
                        exporting = true
                    } label: {
                        SettingsLabel("Export Report", systemImage: "doc.richtext", color: .orange)
                    }
                    .foregroundStyle(.primary)
                }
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
            .sheet(isPresented: $exporting) {
                ExportSheet(name: tr("Sample Report"), report: ReportPage(title: tr("Sample Report"), subtitle: "glass-skeleton") {
                    VStack(spacing: 8) {
                        ReportLine(tr("Hours"), value: "38:30 h")
                        ReportLine(tr("Amount"), value: formatCents(123450, currency: "EUR"))
                    }
                })
            }
        }
    }
}
