import SwiftUI
import GlassUI

/// Every form building block of GlassUI on one screen.
struct FormsView: View {
    @State private var entry = Entry()
    @State private var editing = false
    @State private var hours = ""
    @State private var amount = ""
    @State private var color = "#18793F"
    @State private var message: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button("Edit Entry", systemImage: "square.and.pencil") {
                        editing = true
                    }
                    LabeledContent("Title", value: entry.title)
                } header: {
                    Text("Form Sheet")
                }
                Section {
                    ValueField("Hours", text: $hours, prompt: "0", keyboard: .decimalPad)
                    AmountField("Amount", text: $amount, currency: "EUR")
                    HexField("Color", text: $color)
                } header: {
                    Text("Fields")
                }
                Section {
                    Button("Show Toast", systemImage: "text.bubble") {
                        message = tr("Saved")
                    }
                    NavigationLink("Empty State") {
                        EmptyState("No Entries", systemImage: "tray", message: "Entries you add show up here.", actionTitle: "Add Entry") {
                            message = tr("Added")
                        }
                        .navigationTitle("Empty State")
                    }
                    LabeledContent {
                        Text(verbatim: "Anna Berg")
                    } label: {
                        InitialsAvatar("Anna Berg", color: .indigo)
                    }
                } header: {
                    Text("Views")
                }
            }
            .glassBackground()
            .navigationTitle("Forms")
            .keyboardDismiss()
            .scrollDismissesKeyboard(.interactively)
            .toast($message)
            .sheet(isPresented: $editing) {
                EntryForm(entry) { entry = $0 }
            }
        }
    }
}
