import SwiftUI
import GlassUI

/// Every form building block of GlassUI on one screen.
struct FormsView: View {
    @AppStorage(languageKey) private var language = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Language", selection: $language) {
                        ForEach(showcaseBrand.languages, id: \.self) { code in
                            Text(verbatim: languageName(code)).tag(code)
                        }
                    }
                }
            }
            .glassBackground()
            .navigationTitle("Forms")
        }
    }
}
