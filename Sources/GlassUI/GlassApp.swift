import SwiftUI

extension View {
    /// Applies `brand` to the whole app: accent on every view and window, theme, text size, rounded font when the
    /// brand asks for it, and the app language. Choosing another language rebuilds every view, so all texts switch at
    /// once, and also sets it for system dialogs from the next launch.
    public func glassApp(_ brand: Brand) -> some View {
        modifier(GlassApp(brand: brand))
    }

    /// The brand background behind a list or form instead of the system grey, when the brand has one.
    public func glassBackground() -> some View {
        modifier(GlassBackground())
    }
}

struct GlassApp: ViewModifier {
    let brand: Brand
    @AppStorage(languageKey) private var language = ""
    @AppStorage(themeKey) private var theme = 0
    @AppStorage(textSizeKey) private var textSize = 0
    @AppStorage(accentKey) private var accent = ""

    func body(content: Content) -> some View {
        let current = appLanguage(brand.languages)
        let shade = resolvedAccent(brand, stored: accent)
        content
            .id(current)
            .environment(\.locale, Locale(identifier: current))
            .environment(\.brand, brand)
            .tint(shade.color)
            .fontDesign(brand.rounded ? .rounded : .default)
            .dynamicTypeSize(textSizeRange(textSize))
            .onAppear {
                styleWindows(interfaceStyle(theme), tint: shade.uiColor)
            }
            .onChange(of: theme) {
                styleWindows(interfaceStyle(theme), tint: shade.uiColor)
            }
            .onChange(of: accent) {
                styleWindows(interfaceStyle(theme), tint: shade.uiColor)
            }
            .onChange(of: language) {
                UserDefaults.standard.set([appLanguage(brand.languages)], forKey: "AppleLanguages")
            }
    }
}

struct GlassBackground: ViewModifier {
    @Environment(\.brand) private var brand

    func body(content: Content) -> some View {
        if let background = brand.background {
            content
                .scrollContentBackground(.hidden)
                .background(background.color)
        } else {
            content
        }
    }
}
