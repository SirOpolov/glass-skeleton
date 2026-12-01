<p align="center">
  <img src="docs/logo.svg" width="128" alt="glass-skeleton">
</p>

<h1 align="center">glass-skeleton</h1>

<p align="center">
  <em>The bones of every Liquid Glass iPhone app. Start a new app, skip the baby bugs.</em>
</p>

<p align="center">
  <a href="https://github.com/SirOpolov/glass-skeleton/releases/latest"><img src="https://img.shields.io/github/v/release/SirOpolov/glass-skeleton?include_prereleases&style=flat-square&color=111111&label=release" alt="Release"></a>
  <img src="https://img.shields.io/badge/platform-iOS%2026-111111?style=flat-square" alt="iOS 26">
  <img src="https://img.shields.io/badge/SwiftUI-Liquid%20Glass-111111?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI">
  <img src="https://img.shields.io/badge/dependencies-none-111111?style=flat-square" alt="No dependencies">
  <img src="https://img.shields.io/badge/license-MIT-111111?style=flat-square" alt="MIT license">
</p>

---

> [!NOTE]
> **Status: blueprint (v0.0.x).** The architecture and roadmap are set, the modules are being extracted from shipping apps one by one. APIs shown below are the target shape and may still change until `v0.1.0`.

## Why

Every new SwiftUI app runs into the same small things. None of them is hard, all of them cost an afternoon, and they come back in every project:

- the keyboard has no hide button and covers the Save button
- a sheet closes on a swipe and the typed text is gone
- one form has Cancel on the left, the next one has Done on the right
- value fields are left aligned in one screen and right aligned in the next
- an empty list shows a lonely, left aligned sentence
- the accent colour is set in three places and dark mode forgets one of them
- the language switch only works after a restart
- screenshots for the store are done by hand, light and dark, every release

glass-skeleton solves each of these **once**, in small opt-in modules, and ships an app template that is uniform from the first build.

## Highlights

| | |
|---|---|
| 🎨 **One line of branding** | Pass a `Brand` and the whole app follows: tint, backgrounds, light and dark. Fixed for a product look or user selectable with swatches, colour picker and hex. |
| ⌨️ **Keyboard that behaves** | A single floating hide keyboard button above every keyboard, interactive dismiss on scroll, never a stray Done in a toolbar. |
| 📝 **Forms that never lose data** | `FormSheet` with Cancel and Save in the system places, Save disabled while errors exist, swipe to dismiss blocked while the form is dirty, errors in the section footer. |
| 🌍 **Live language switch** | English and German out of the box, switches every text at once, no restart. |
| 📅 **Calendar** | ISO weeks, week numbers, a month grid with your own cell content, mini months for a year view, a month picker field. |
| ✉️ **SMTP** | TLS and STARTTLS connection, SMTP client, MIME builder with UTF-8 headers and attachments. No dependencies. |
| 🔒 **App lock** | Face ID, Touch ID or passcode, a privacy cover in the app switcher, shown above every open sheet. |
| 💾 **Storage and backup** | Atomic JSON files with file protection, sealed fields with a Keychain key, password encrypted backups. |
| 📄 **Export** | Render any SwiftUI view to PDF or PNG, a printable report page and a share sheet. |
| 🚀 **Springjump template** | One script creates a new app: XcodeGen project, CI, unsigned IPA releases, screenshot tests in light and dark. |

## Modules

Link only what you need. Every module is a separate library product of one Swift package.

```mermaid
graph BT
  Core[GlassCore<br/><sub>language, colours, keychain</sub>]
  UI[GlassUI<br/><sub>brand, forms, fields, settings</sub>]
  Cal[GlassCalendar<br/><sub>dates, month grid</sub>]
  Lock[GlassLock<br/><sub>Face ID, privacy cover</sub>]
  Mail[GlassMail<br/><sub>TLS, SMTP, MIME</sub>]
  Store[GlassStorage<br/><sub>files, sealing, backup</sub>]
  Export[GlassExport<br/><sub>PDF, PNG, share</sub>]
  UI --> Core
  Cal --> UI
  Lock --> UI
  Export --> UI
  Mail --> Core
  Store --> Core
```

| Module | What you get |
|---|---|
| `GlassCore` | `tr` for live localization, app language and locale, `Shade` (light and dark colour), hex parsing, WCAG contrast ratio, Keychain helpers, `FormError` |
| `GlassUI` | `Brand`, `.glassApp(brand:)`, `FormSheet`, `keyboardDismiss()`, `ValueField`, `AmountInput`, `EmptyState`, `SettingsLabel`, toasts, ready made settings sections |
| `GlassCalendar` | ISO calendar math, `MonthGrid`, `MiniMonth`, `MonthField` |
| `GlassLock` | `.appLock(enabled:)`, `LockScreen`, `PrivacyCover` |
| `GlassMail` | `Connection`, `SMTP`, `MailMessage`, MIME builder |
| `GlassStorage` | `JSONFileStore`, field sealing, password backups |
| `GlassExport` | `renderPDF`, `renderPNG`, `ReportPage`, `ExportSheet` |

## A glimpse

> Target API for `v0.1.0`.

```swift
import SwiftUI
import GlassUI

let brand = Brand(
    name: "Tidepool",
    accent: Shade(light: "#1A8F8A", dark: "#7FDBD6"),
    accentPolicy: .selectable(swatches: .system)
)

@main
struct TidepoolApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Today", systemImage: "sun.max") { TodayView() }
                Tab("Settings", systemImage: "gearshape") { SettingsView() }
            }
            .glassApp(brand: brand)
        }
    }
}
```

A form without a single baby bug:

```swift
FormSheet("New Entry", isDirty: draft != original, errors: errors) {
    Section {
        TextField("Title", text: $draft.title)
        ValueField("Hours", text: $draft.hours)
    } footer: {
        ErrorText(errors)
    }
} onSave: {
    store.save(draft)
}
```

Settings built from blocks:

```swift
Form {
    AppearanceSection(brand: brand)
    LanguageSection()
    AboutSection()
}
```

## Fixed or selectable brand

| | `.fixed` | `.selectable` |
|---|---|---|
| Accent | always the brand colour | user picks a swatch, colour or hex, reset to default |
| Settings | accent picker hidden | accent picker shown |
| Fits | products with a strong identity | tools and utilities |

The package itself carries **no branding**. Your colours stay in your app, so open source and closed source apps use the same skeleton.

## Springjump a new app

> Arrives with the template in `v0.1.0`.

```sh
scripts/new-app.sh Tidepool com.example
# or, for a closed source app without a LICENSE:
scripts/new-app.sh Tidepool com.example --proprietary
```

You get:

```
Tidepool/
├── project.yml              XcodeGen, iOS 26, portrait, glass-skeleton by tag
├── Tidepool/
│   ├── TidepoolApp.swift    .glassApp(brand:), tabs, settings
│   ├── en.lproj/            English strings
│   └── de.lproj/            German strings
├── TidepoolTests/
├── TidepoolUITests/         screenshots of every tab, light and dark
├── .github/workflows/       tests on push, IPA release on tag
├── README.md
└── LICENSE                  MIT, left out with --proprietary
```

## The baby bug checklist

What every screen gets for free:

- [x] hide keyboard button above the keyboard, nothing else in the keyboard toolbar
- [x] scroll dismisses the keyboard interactively
- [x] Cancel left, Save right, inline title in sheets
- [x] system back button on pushed screens, never hidden or replaced
- [x] swipe down blocked while a form has changes
- [x] Save disabled with errors, messages under the section
- [x] values right aligned with monospaced digits, labels left
- [x] empty states centred, multiline centred
- [x] one accent everywhere, in light and dark
- [x] Dynamic Type respected, minimum 44 pt touch targets
- [x] haptics on success, error and selection
- [x] every string in English and German

## Built on real apps

glass-skeleton is extracted from apps that ship on iPhones every day, among them [dispatch](https://github.com/SirOpolov/dispatch) (IMAP and SMTP mail) and [nightshift](https://github.com/SirOpolov/nightshift) (shift calendar). Only generic building blocks move into the package, app features stay in their apps.

## Roadmap

- [x] **v0.0.1 Blueprint**: architecture, module plan, README
- [ ] Foundation: package, Showcase app, CI, `GlassCore`
- [ ] Uniform UI: `Brand`, `.glassApp`, forms, fields, settings sections
- [ ] Feature modules: calendar, lock, mail, storage, export
- [ ] **v0.1.0 Springjump**: app template, `new-app.sh`, screenshot harness, docs

## Requirements

- iOS 26, Xcode 26, Swift 5 language mode
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) for the template
- No third-party dependencies

## Contributing

Issues and pull requests are welcome. Keep it simple: free functions for logic with unit tests, thin views, doc blocks instead of comments, every string in English and German.

## License

[MIT](LICENSE)
