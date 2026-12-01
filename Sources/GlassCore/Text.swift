import Foundation

/// True for an empty text or one with only spaces and line breaks.
public func isBlank(_ text: String) -> Bool {
    text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

/// Up to two initials of a name, like "AB" for "anna berg".
public func initials(_ name: String) -> String {
    name.split(separator: " ").prefix(2).compactMap(\.first).map { String($0) }.joined().uppercased()
}

/// The version and build of the app, like "1.2 (4)".
public func appVersion(_ bundle: Bundle = .main) -> String {
    let version = bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    let build = bundle.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    return version + " (" + build + ")"
}
