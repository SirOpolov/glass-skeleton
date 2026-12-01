import Foundation

/// The `UserDefaults` key of the language chosen in the app.
public let languageKey = "language"

/// The languages every app offers unless its `Brand` says otherwise. The first one is the fallback.
public let defaultLanguages = ["en", "de"]

/// The first iPhone language the app supports, the first supported language otherwise.
public func systemLanguage(_ supported: [String] = defaultLanguages) -> String {
    let preferred = Locale.preferredLanguages.map { String($0.prefix { $0 != "-" && $0 != "_" }) }
    return preferred.first { supported.contains($0) } ?? supported.first ?? "en"
}

/// The language chosen in the app, or the iPhone language until one is chosen.
public func appLanguage(_ supported: [String] = defaultLanguages, defaults: UserDefaults = .standard) -> String {
    if let stored = defaults.string(forKey: languageKey), supported.contains(stored) {
        return stored
    }
    return systemLanguage(supported)
}

/// The locale of the app language, for dates, numbers, month and day names.
public func appLocale() -> Locale {
    Locale(identifier: appLanguage())
}

/// A text of `bundle` in the app language. Unlike `String(localized:)` it follows a language switch right away,
/// because it reads the strings of the chosen language directly.
public func tr(_ key: String.LocalizationValue, bundle: Bundle = .main) -> String {
    let language = appLanguage()
    let localized = bundle.path(forResource: language, ofType: "lproj").flatMap { Bundle(path: $0) } ?? bundle
    return String(localized: key, bundle: localized, locale: Locale(identifier: language))
}

/// A text of glass-skeleton itself in the app language.
public func glassText(_ key: String.LocalizationValue) -> String {
    tr(key, bundle: glassBundle)
}

/// The name of a language in that language, like "Deutsch" for "de".
public func languageName(_ code: String) -> String {
    Locale(identifier: code).localizedString(forLanguageCode: code).map { $0.prefix(1).uppercased() + $0.dropFirst() } ?? code
}
