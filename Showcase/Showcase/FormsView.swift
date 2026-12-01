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
    @State private var people = ["Anna Berg", "Ben Kurz", "Clara Wolf"].map(Person.init)
    @State private var deleting: Person?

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
                Section {
                    ForEach(people) { person in
                        Text(verbatim: person.name)
                            .confirmationDialog("Delete this row?", isPresented: isShowing($deleting, person.id), titleVisibility: .visible) {
                                Button("Delete \(person.name)", role: .destructive) {
                                    people.removeAll { $0.id == person.id }
                                }
                            }
                            .swipeActions {
                                Button(role: .destructive) {
                                    deleting = person
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    Text("Swipe to Delete")
                }
                Section {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        Button {
                            message = tr("Opened")
                        } label: {
                            MenuTile("Overview", systemImage: "chart.pie.fill")
                        }
                        .buttonStyle(.plain)
                        Button {
                            message = tr("Opened")
                        } label: {
                            MenuTile("Settings", systemImage: "gearshape.fill")
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Menu Tiles")
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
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

/// A row of the swipe to delete sample.
struct Person: Identifiable {
    let id = UUID()
    let name: String

    init(_ name: String) {
        self.name = name
    }
}
