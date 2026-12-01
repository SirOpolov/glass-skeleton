import SwiftUI
import GlassUI

/// Every form building block of GlassUI on one screen.
struct FormsView: View {
    @AppStorage(languageKey) private var language = ""
    @State private var entry = Entry()
    @State private var editing = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button("Edit Entry", systemImage: "square.and.pencil") {
                        editing = true
                    }
                    LabeledContent("Title", value: entry.title)
                }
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
            .sheet(isPresented: $editing) {
                EntryForm(entry) { entry = $0 }
            }
        }
    }
}
