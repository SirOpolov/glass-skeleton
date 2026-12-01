import SwiftUI

/// A centred empty state for a list or screen without content: symbol, title, a centred message and an optional
/// prominent action.
public struct EmptyState: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let message: LocalizedStringKey?
    private let actionTitle: LocalizedStringKey?
    private let action: (() -> Void)?

    public init(_ title: LocalizedStringKey, systemImage: String, message: LocalizedStringKey? = nil, actionTitle: LocalizedStringKey? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            if let message {
                Text(message)
                    .multilineTextAlignment(.center)
            }
        } actions: {
            if let actionTitle, let action {
                ProminentButton(actionTitle, systemImage: "plus", action: action)
            }
        }
    }
}

/// The main action of a screen as a prominent glass button, like on welcome and empty screens.
public struct ProminentButton: View {
    private let title: LocalizedStringKey
    private let systemImage: String?
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Group {
                if let systemImage {
                    Label(title, systemImage: systemImage)
                } else {
                    Text(title)
                }
            }
            .font(.headline)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .buttonStyle(.glassProminent)
    }
}

/// A settings row label with a white symbol on a coloured rounded square, like the iOS Settings app.
public struct SettingsLabel: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let color: Color

    public init(_ title: LocalizedStringKey, systemImage: String, color: Color) {
        self.title = title
        self.systemImage = systemImage
        self.color = color
    }

    public var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 29, height: 29)
                .background(color, in: .rect(cornerRadius: 7))
        }
    }
}

/// A coloured circle with up to two initials of a name.
public struct InitialsAvatar: View {
    private let name: String
    private let color: Color
    private let size: CGFloat

    public init(_ name: String, color: Color, size: CGFloat = 32) {
        self.name = name
        self.color = color
        self.size = size
    }

    public var body: some View {
        Circle()
            .fill(color.gradient)
            .frame(width: size, height: size)
            .overlay {
                Text(verbatim: initials(name))
                    .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)
    }
}

/// True while `item` holds the record with `id`, so a confirmation dialog on that record's row opens anchored at
/// the row instead of detached from the list. Closing the dialog clears `item`.
public func isShowing<T: Identifiable>(_ item: Binding<T?>, _ id: T.ID) -> Binding<Bool> {
    Binding(get: { item.wrappedValue?.id == id }, set: { if !$0 { item.wrappedValue = nil } })
}
