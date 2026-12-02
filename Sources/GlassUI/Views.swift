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

/// A settings row label with a white or black symbol, whichever reads better, on a coloured rounded square, like the iOS Settings app.
public struct SettingsLabel: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    private let color: Color
    @Environment(\.colorScheme) private var colorScheme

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
                .foregroundStyle(contrastForeground(on: color, in: colorScheme))
                .frame(width: 29, height: 29)
                .background(color, in: .rect(cornerRadius: 7))
        }
    }
}

/// A button face for a start menu grid: the symbol in white on the accent and the title on a card, at least 64 points
/// high. Put it in a `Button` with `.buttonStyle(.plain)` inside a two column `LazyVGrid`.
public struct MenuTile: View {
    private let title: LocalizedStringKey
    private let systemImage: String
    @Environment(\.brand) private var brand
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(accentKey) private var accent = ""

    public init(_ title: LocalizedStringKey, systemImage: String) {
        self.title = title
        self.systemImage = systemImage
    }

    public var body: some View {
        let shade = resolvedAccent(brand, stored: accent)
        let accentHex = colorScheme == .dark ? shade.dark : shade.light
        let iconForeground = Color(uiColor: uiColor(contrastForeground(accentHex)))
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.body.bold())
                .foregroundStyle(iconForeground)
                .frame(width: 36, height: 36)
                .background(.tint, in: .rect(cornerRadius: 10))
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 64)
        .background(Color.card, in: .rect(cornerRadius: 16))
        .contentShape(.rect(cornerRadius: 16))
    }
}

/// A coloured circle with up to two initials of a name, in white or black, whichever reads better.
public struct InitialsAvatar: View {
    private let name: String
    private let color: Color
    private let size: CGFloat
    @Environment(\.colorScheme) private var colorScheme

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
                    .foregroundStyle(contrastForeground(on: color, in: colorScheme))
            }
            .accessibilityHidden(true)
    }
}

/// True while `item` holds the record with `id`, so a confirmation dialog on that record's row opens anchored at
/// the row instead of detached from the list. Closing the dialog clears `item`.
public func isShowing<T: Identifiable>(_ item: Binding<T?>, _ id: T.ID) -> Binding<Bool> {
    Binding(get: { item.wrappedValue?.id == id }, set: { if !$0 { item.wrappedValue = nil } })
}
