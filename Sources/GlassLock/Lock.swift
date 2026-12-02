import LocalAuthentication
import SwiftUI
import UIKit
import GlassUI

/// The `UserDefaults` key of the app lock setting.
public let lockKey = "lock"

/// True when the iPhone has a passcode, so the app lock can use Face ID, Touch ID or the passcode.
public func canLock() -> Bool {
    var error: NSError?
    return LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
}

/// The name of the lock on this iPhone: "Face ID", "Touch ID", "Optic ID" or "Passcode".
public func lockName() -> String {
    let context = LAContext()
    var error: NSError?
    _ = context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    switch context.biometryType {
    case .faceID: return "Face ID"
    case .touchID: return "Touch ID"
    case .opticID: return "Optic ID"
    default: return glassText("Passcode")
    }
}

/// Asks for Face ID, Touch ID or the passcode with a new context every time. True when the owner confirmed, and also
/// when the iPhone has no passcode at all, so nobody is ever locked out of their own data.
@MainActor
public func authenticate(reason: String) async -> Bool {
    let context = LAContext()
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else { return true }
    return (try? await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
}

/// The screen over the app while it is locked, with a button to try again after a cancelled prompt.
public struct LockScreen: View {
    private let name: String
    private let background: Color
    private let unlock: () -> Void

    public init(name: String, background: Color = Color(uiColor: .systemBackground), unlock: @escaping () -> Void) {
        self.name = name
        self.background = background
        self.unlock = unlock
    }

    public var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            VStack(spacing: 6) {
                Text(verbatim: name)
                    .font(.title2.bold())
                Text(verbatim: glassText("Locked"))
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            Button(action: unlock) {
                Label(glassText("Unlock"), systemImage: "lock.open")
                    .font(.headline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.glassProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(background)
    }
}

/// An opaque cover while the app is not active, so the app switcher never shows its content.
public struct PrivacyCover: View {
    private let systemImage: String
    private let background: Color

    public init(systemImage: String, background: Color = Color(uiColor: .systemBackground)) {
        self.systemImage = systemImage
        self.background = background
    }

    public var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 64))
            .foregroundStyle(.tint)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(background)
            .accessibilityHidden(true)
    }
}

/// A window above the app and every sheet, so the lock screen and the privacy cover also hide forms and sheets that
/// were open when the app left the foreground.
@MainActor
public final class Shield {
    private var window: UIWindow?

    public init() {}

    /// Shows `content` above everything in the first window scene, replacing what was shown before.
    public func show(_ content: some View, style: UIUserInterfaceStyle, tint: UIColor) {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        let window = window ?? UIWindow(windowScene: scene)
        window.windowLevel = UIWindow.Level(rawValue: UIWindow.Level.alert.rawValue + 1)
        window.overrideUserInterfaceStyle = style
        window.tintColor = tint
        window.rootViewController = UIHostingController(rootView: content)
        window.isHidden = false
        self.window = window
    }

    /// Removes the window, so the app is visible again.
    public func hide() {
        window?.isHidden = true
        window = nil
    }
}

extension View {
    /// Locks the app with Face ID, Touch ID or the passcode while `enabled`, and covers it in the app switcher while
    /// `cover` is on. Both show the brand background when the brand has one. The app locks when it goes to the
    /// background and asks once when it comes back, never again after a cancelled prompt, so it cannot loop. Apply it
    /// outside `.glassApp`, so a language switch never locks.
    public func appLock(_ enabled: Bool, brand: Brand, reason: String, cover: Bool = true, symbol: String = "lock.fill") -> some View {
        modifier(AppLock(enabled: enabled, brand: brand, reason: reason, cover: cover, symbol: symbol))
    }
}

struct AppLock: ViewModifier {
    let enabled: Bool
    let brand: Brand
    let reason: String
    let cover: Bool
    let symbol: String
    @Environment(\.scenePhase) private var phase
    @AppStorage(accentKey) private var accent = ""
    @AppStorage(themeKey) private var theme = 0
    @State private var locked: Bool
    @State private var checking = false
    @State private var asks = true
    @State private var shield = Shield()

    init(enabled: Bool, brand: Brand, reason: String, cover: Bool, symbol: String) {
        self.enabled = enabled
        self.brand = brand
        self.reason = reason
        self.cover = cover
        self.symbol = symbol
        _locked = State(initialValue: enabled)
    }

    func body(content: Content) -> some View {
        content
            .onChange(of: phase, initial: true) { _, new in
                if new == .background {
                    locked = enabled
                    asks = true
                }
                if new == .active && asks {
                    asks = false
                    if enabled && locked {
                        unlock()
                    }
                }
                update(new)
            }
            .onChange(of: locked) {
                update(phase)
            }
            .onChange(of: enabled) {
                if !enabled {
                    locked = false
                }
                update(phase)
            }
    }

    private func update(_ current: ScenePhase) {
        let background = brand.background?.color ?? Color(uiColor: .systemBackground)
        if enabled && locked {
            show(LockScreen(name: brand.name, background: background) { unlock() })
        } else if cover && current != .active {
            show(PrivacyCover(systemImage: symbol, background: background))
        } else {
            shield.hide()
        }
    }

    private func show(_ view: some View) {
        let shade = resolvedAccent(brand, stored: accent)
        let styled = view
            .environment(\.locale, Locale(identifier: appLanguage(brand.languages)))
            .tint(shade.color)
        shield.show(styled, style: interfaceStyle(theme), tint: shade.uiColor)
    }

    private func unlock() {
        guard !checking else { return }
        checking = true
        Task {
            if await authenticate(reason: reason) {
                locked = false
            }
            checking = false
        }
    }
}
