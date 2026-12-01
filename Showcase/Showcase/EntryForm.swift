import SwiftUI
import GlassUI

/// A sample entry for the form demo.
struct Entry: Equatable {
    var title = ""
    var note = ""
}

/// The messages of an entry that cannot be saved yet.
func entryErrors(_ entry: Entry) -> [String] {
    isBlank(entry.title) ? [tr("Enter a title.")] : []
}

/// A `FormSheet` for a sample entry.
struct EntryForm: View {
    let original: Entry
    let onSave: (Entry) -> Void
    @State private var entry: Entry

    init(_ entry: Entry, onSave: @escaping (Entry) -> Void) {
        original = entry
        self.onSave = onSave
        _entry = State(initialValue: entry)
    }

    var body: some View {
        FormSheet("Entry", isDirty: entry != original, errors: entryErrors(entry)) {
            onSave(entry)
        } onDelete: {
            onSave(Entry())
        } content: {
            Section {
                TextField("Title", text: $entry.title)
                TextField("Note", text: $entry.note, axis: .vertical)
            } footer: {
                ErrorText(entryErrors(entry))
            }
        }
    }
}
