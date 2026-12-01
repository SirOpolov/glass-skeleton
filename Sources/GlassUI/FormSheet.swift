import SwiftUI

/// A form in a sheet that behaves the same in every app: inline title, Cancel on the left and Save on the right,
/// Save disabled while there are errors, swipe down blocked and Cancel asking before changes are thrown away,
/// the keyboard hidden by scrolling or the hide keyboard button, and an optional Delete at the bottom.
public struct FormSheet<Content: View>: View {
    private let title: LocalizedStringKey
    private let isDirty: Bool
    private let errors: [String]
    private let saveTitle: String?
    private let onSave: () -> Void
    private let onDelete: (() -> Void)?
    private let content: Content
    @Environment(\.dismiss) private var dismiss
    @State private var discarding = false
    @State private var deleting = false

    /// A form sheet titled `title`. `onSave` runs before the sheet closes, `onDelete` adds a Delete button that asks first.
    public init(_ title: LocalizedStringKey, isDirty: Bool = false, errors: [String] = [], saveTitle: String? = nil, onSave: @escaping () -> Void, onDelete: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.isDirty = isDirty
        self.errors = errors
        self.saveTitle = saveTitle
        self.onSave = onSave
        self.onDelete = onDelete
        self.content = content()
    }

    public var body: some View {
        NavigationStack {
            Form {
                content
                if onDelete != nil {
                    Section {
                        Button(role: .destructive) {
                            deleting = true
                        } label: {
                            Text(verbatim: glassText("Delete"))
                                .frame(maxWidth: .infinity)
                        }
                        .confirmationDialog(glassText("Delete this item?"), isPresented: $deleting, titleVisibility: .visible) {
                            Button(glassText("Delete"), role: .destructive) {
                                onDelete?()
                                dismiss()
                            }
                        } message: {
                            Text(verbatim: glassText("This cannot be undone."))
                        }
                    }
                }
            }
            .glassBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .interactiveDismissDisabled(isDirty)
            .keyboardDismiss()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(glassText("Cancel")) {
                        if isDirty {
                            discarding = true
                        } else {
                            dismiss()
                        }
                    }
                    .confirmationDialog(glassText("Discard your changes?"), isPresented: $discarding, titleVisibility: .visible) {
                        Button(glassText("Discard Changes"), role: .destructive) {
                            dismiss()
                        }
                        Button(glassText("Keep Editing"), role: .cancel) {}
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(saveTitle ?? glassText("Save")) {
                        onSave()
                        dismiss()
                    }
                    .disabled(!errors.isEmpty)
                }
            }
        }
    }
}

extension View {
    /// A Done button on the right that closes a sheet without a form, like an info or preview sheet.
    public func doneButton() -> some View {
        modifier(DoneButton())
    }
}

struct DoneButton: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(glassText("Done")) {
                        dismiss()
                    }
                }
            }
    }
}

/// Error lines for a form section footer, in the system red with a symbol. Shows nothing without errors.
public struct ErrorText: View {
    private let errors: [String]

    public init(_ errors: [String]) {
        self.errors = errors
    }

    public var body: some View {
        if !errors.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(errors, id: \.self) { error in
                    Label(error, systemImage: "exclamationmark.circle")
                }
            }
            .foregroundStyle(.red)
        }
    }
}
