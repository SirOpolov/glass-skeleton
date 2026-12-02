import SwiftUI

/// Theme, text size and, for a selectable brand, the accent colour with swatches, a colour picker and a hex code.
public struct AppearanceSection: View {
    @Environment(\.brand) private var brand
    @AppStorage(themeKey) private var theme = 0
    @AppStorage(textSizeKey) private var textSize = 0
    @AppStorage(accentKey) private var accent = ""
    @Environment(\.colorScheme) private var colorScheme

    public init() {}

    public var body: some View {
        Section {
            Picker(glassText("Theme"), selection: $theme) {
                Text(verbatim: glassText("Auto")).tag(0)
                Text(verbatim: glassText("Light")).tag(1)
                Text(verbatim: glassText("Dark")).tag(2)
            }
            .pickerStyle(.segmented)
            Picker(glassText("Text Size"), selection: $textSize) {
                ForEach(Array(textSizeNames().enumerated()), id: \.offset) { index, name in
                    Text(verbatim: name).tag(index)
                }
            }
            if brand.isSelectable {
                swatches
                ColorPicker(glassText("Custom Color"), selection: Binding(get: { resolvedAccent(brand, stored: accent).color }, set: { accent = hexString($0) }), supportsOpacity: false)
                HexField(LocalizedStringKey(glassText("Hex Code")), text: $accent)
                if !accent.isEmpty {
                    Button(glassText("Restore Default Color")) {
                        accent = ""
                    }
                }
            }
        } header: {
            Text(verbatim: glassText("Appearance"))
        }
        .sensoryFeedback(.selection, trigger: theme)
        .sensoryFeedback(.selection, trigger: accent)
    }

    private var swatches: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 8)], spacing: 8) {
            ForEach(brand.swatches, id: \.self) { shade in
                let selected = resolvedAccent(brand, stored: accent) == shade
                Button {
                    accent = shade == brand.accent ? "" : shade.light
                } label: {
                    Circle()
                        .fill(shade.color.gradient)
                        .frame(width: 32, height: 32)
                        .overlay {
                            if selected {
                                let fg = colorScheme == .dark ? shade.dark : shade.light
                                Image(systemName: "checkmark")
                                    .font(.footnote.bold())
                                    .foregroundStyle(Color(uiColor: uiColor(contrastForeground(fg))))
                            }
                        }
                        .padding(4)
                        .overlay {
                            Circle()
                                .strokeBorder(selected ? shade.color : Color.clear, lineWidth: 2)
                        }
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(.circle)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: shade.light))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
    }
}

/// The app language out of the brand languages, each in its own language. Switches every text at once.
public struct LanguageSection: View {
    @Environment(\.brand) private var brand
    @AppStorage(languageKey) private var language = ""

    public init() {}

    public var body: some View {
        Section {
            Picker(glassText("Language"), selection: Binding(get: { appLanguage(brand.languages) }, set: { language = $0 })) {
                ForEach(brand.languages, id: \.self) { code in
                    Text(verbatim: languageName(code)).tag(code)
                }
            }
        }
    }
}

/// A link in the About section.
public struct AboutLink: Hashable {
    public var title: String
    public var systemImage: String
    public var url: URL

    public init(_ title: String, systemImage: String, url: URL) {
        self.title = title
        self.systemImage = systemImage
        self.url = url
    }
}

/// The app version and build, and links like the website, source code or privacy policy.
public struct AboutSection: View {
    private let links: [AboutLink]

    public init(links: [AboutLink] = []) {
        self.links = links
    }

    public var body: some View {
        Section {
            LabeledContent(glassText("Version"), value: appVersion())
            ForEach(links, id: \.self) { link in
                Link(destination: link.url) {
                    Label(link.title, systemImage: link.systemImage)
                }
            }
        } header: {
            Text(verbatim: glassText("About"))
        }
    }
}

/// A destructive action in its own section, centred and red, that asks before it runs.
public struct DangerSection: View {
    private let title: String
    private let message: String
    private let action: () -> Void
    @State private var asking = false

    public init(_ title: String, message: String, action: @escaping () -> Void) {
        self.title = title
        self.message = message
        self.action = action
    }

    public var body: some View {
        Section {
            Button(role: .destructive) {
                asking = true
            } label: {
                Text(verbatim: title)
                    .frame(maxWidth: .infinity)
            }
            .confirmationDialog(title, isPresented: $asking, titleVisibility: .visible) {
                Button(title, role: .destructive, action: action)
            } message: {
                Text(verbatim: message)
            }
        }
    }
}
