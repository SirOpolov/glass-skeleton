<p align="center">
  <img src="docs/glass-gear.svg" width="128" alt="glass-skeleton">
</p>

<h1 align="center">glass-skeleton</h1>

<p align="center">
  <em>The bones of every Liquid Glass iPhone app. Start a new app, skip the baby bugs.</em>
</p>

<p align="center">
  <a href="https://github.com/SirOpolov/glass-skeleton/releases/latest"><img src="https://img.shields.io/github/v/release/SirOpolov/glass-skeleton?include_prereleases&style=flat-square&color=111111&label=release" alt="Release"></a>
  <a href="https://github.com/SirOpolov/glass-skeleton/actions/workflows/build.yml"><img src="https://github.com/SirOpolov/glass-skeleton/actions/workflows/build.yml/badge.svg?branch=main" alt="CI"></a>
  <img src="https://img.shields.io/badge/platform-iOS%2026-111111?style=flat-square" alt="iOS 26">
  <img src="https://img.shields.io/badge/SwiftUI-Liquid%20Glass-111111?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI">
  <img src="https://img.shields.io/badge/dependencies-none-111111?style=flat-square" alt="No dependencies">
  <img src="https://img.shields.io/badge/license-MIT-111111?style=flat-square" alt="MIT license">
  <a href="https://pay.msero.de"><img src="https://img.shields.io/badge/donate-PayPal-111111?style=flat-square&logo=paypal&logoColor=white" alt="Donate with PayPal"></a>
</p>

---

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

glass-skeleton solves each of these **once**, in small opt-in modules, and ships an app template that is uniform from the first build. See the full [baby bug checklist](docs/baby-bugs.md).

## Highlights

| | |
|---|---|
| 🎨 **One line of branding** | Pass a `Brand` and the whole app follows: tint on every view and window, list background, light and dark. Fixed for a product look or selectable with swatches, colour picker and hex. |
| ⌨️ **Keyboard that behaves** | One floating hide keyboard button above every keyboard, interactive dismiss on scroll. |
| 📝 **Forms that never lose data** | `FormSheet`: Cancel left, Save right, Save disabled with errors, swipe down blocked and Cancel asking while there are changes. |
| 🌍 **Live language switch** | English and German out of the box, every text switches at once, no restart. |
| 📅 **Calendar** | ISO weeks and week numbers, a month grid with your own cell content, a year overview, month paging and a month field. |
| ✉️ **Mail** | TLS and STARTTLS, SMTP and IMAP clients, MIME builder and parser with UTF-8 headers, charsets and attachments. |
| 🔒 **App lock** | Face ID, Touch ID or passcode and a privacy cover in the app switcher, above every open sheet, without prompt loops. |
| 💾 **Storage** | Atomic JSON files with file protection, sealed fields with a Keychain key, password sealed backups, record merge. |
| 📄 **Export** | Any SwiftUI view to PDF or PNG, a printable report page and an export sheet with preview and share. |
| 🚀 **Springjump template** | One script creates a new app: XcodeGen project, CI, screenshots in light and dark, unsigned IPA releases. |

## Modules

Link only what you need. Every module is a library product of one Swift package.

```mermaid
graph BT
  Core[GlassCore<br/><sub>language, colours, amounts, keychain</sub>]
  UI[GlassUI<br/><sub>brand, forms, fields, settings</sub>]
  Cal[GlassCalendar<br/><sub>dates, month grid</sub>]
  Lock[GlassLock<br/><sub>Face ID, privacy cover</sub>]
  Mail[GlassMail<br/><sub>TLS, SMTP, IMAP, MIME</sub>]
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
| `GlassCore` | `tr` and `appLanguage` for live localization, `Shade`, `rgb`, `hex`, `contrastRatio`, `parseCents`, `typedAmount`, `completedAmount`, `formatCents`, `Keychain`, `isBlank`, `initials`, `appVersion` |
| `GlassUI` | `Brand`, `.glassApp`, `.glassBackground`, `FormSheet`, `ErrorText`, `.doneButton`, `.keyboardDismiss`, `ValueField`, `AmountField`, `HexField`, `EmptyState`, `ProminentButton`, `SettingsLabel`, `MenuTile`, `InitialsAvatar`, `.toast`, `isShowing`, `AppearanceSection`, `LanguageSection`, `AboutSection`, `DangerSection` (re-exports `GlassCore`) |
| `GlassCalendar` | `weeks`, `weekNumber`, `dayKey`, `monthKey`, `addMonths`, `monthTitle`, `MonthGrid`, `MiniMonth`, `YearGrid`, `MonthHeader`, `MonthField` |
| `GlassLock` | `.appLock`, `authenticate`, `canLock`, `lockName`, `LockScreen`, `PrivacyCover`, `Shield` |
| `GlassMail` | `SMTP`, `IMAP`, `Connection`, `OutgoingMail`, `mimeMessage`, `parseMail`, `decodeWords`, `folderName` |
| `GlassStorage` | `JSONFileStore`, `loadJSONFile`, `saveJSONFile`, `seal`, `unseal`, `keychainKey`, `sealData`, `openSealed`, `passwordErrors`, `mergeNewer` |
| `GlassExport` | `renderPDF`, `renderPNG`, `ReportPage`, `ReportLine`, `ExportSheet` |

## Install

**Swift Package Manager** in Xcode: *File, Add Package Dependencies*, `https://github.com/SirOpolov/glass-skeleton`, then pick the products you need.

**XcodeGen**:

```yaml
packages:
  GlassSkeleton:
    url: https://github.com/SirOpolov/glass-skeleton
    from: 0.3.0
targets:
  MyApp:
    dependencies:
      - package: GlassSkeleton
        product: GlassUI
```

## Usage

### The app

```swift
import SwiftUI
import GlassUI

let brand = Brand(name: "Tidepool", accent: Shade(light: "#0E7C86", dark: "#4FD1DB"))

@main
struct TidepoolApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Today", systemImage: "sun.max") { TodayView() }
                Tab("Settings", systemImage: "gearshape") { SettingsView() }
            }
            .glassApp(brand)
        }
    }
}
```

### A form without a single baby bug

```swift
FormSheet("New Entry", isDirty: draft != original, errors: errors) {
    store.save(draft)
} content: {
    Section {
        TextField("Title", text: $draft.title)
        ValueField("Hours", text: $draft.hours, keyboard: .decimalPad)
        AmountField("Amount", text: $draft.amount, currency: "EUR")
    } footer: {
        ErrorText(errors)
    }
}
```

### Settings from blocks

```swift
Form {
    AppearanceSection()
    LanguageSection()
    AboutSection(links: [AboutLink("Source Code", systemImage: "chevron.left.forwardslash.chevron.right", url: repo)])
    DangerSection("Delete All Data", message: "This cannot be undone.") { store.clear() }
}
.glassBackground()
```

### Calendar

```swift
MonthHeader(year: $year, month: $month)
MonthGrid(year: year, month: month, selected: day, fill: { shiftColor($0) }, onTap: { day = $0 }) { date in
    Text(shiftName(date)).font(.caption2)
}
```

### App lock

```swift
TabView { ... }
    .glassApp(brand)
    .appLock(lockEnabled, brand: brand, reason: "Unlock your notes")
```

### Mail

```swift
let mail = OutgoingMail(from: "me@example.com", name: "Me", to: ["you@example.com"], subject: "Hello", body: "Hi")
let smtp = try await SMTP(host: "smtp.example.com", port: 465, login: "me@example.com", password: password)
try await smtp.deliver(from: mail.from, to: mail.recipients, message: mimeMessage(mail))
```

### Storage

```swift
let notes = JSONFileStore<Note>(directory: supportFolder("notes"), prefix: "note")
try notes.save(note)
let (loaded, broken) = notes.load()
let backup = try sealData(encodeJSON(loaded), password: password)
```

### Export

```swift
.sheet(isPresented: $exporting) {
    ExportSheet(name: "Report 2026", report: ReportPage(title: "2026") {
        ReportLine("Hours", value: "1.204:30 h")
    })
}
```

## Fixed or selectable brand

| | `.fixed` | `.selectable(swatches)` |
|---|---|---|
| Accent | always the brand colour | a swatch, any colour or a hex code, reset to default |
| Settings | accent picker hidden | accent picker shown |
| Fits | products with a strong identity | tools and utilities |

The default accent is `glassGreen`, readable as text on white and black. The package carries **no branding**: your colours stay in your app, so open and closed source apps share the same skeleton.

## Springjump a new app

```sh
scripts/new-app.sh Tidepool com.example
# closed source, without LICENSE:
scripts/new-app.sh Tidepool com.example --proprietary
```

You get:

```
tidepool/
├── project.yml              XcodeGen, iOS 26, portrait, glass-skeleton from 0.3.0
├── Tidepool/
│   ├── App.swift            brand, .glassApp, tabs
│   ├── HomeView.swift       centred empty state
│   ├── SettingsView.swift   appearance, language, about
│   ├── Assets.xcassets      glass gear app icon to replace
│   ├── en.lproj/            English strings
│   └── de.lproj/            German strings
├── TidepoolTests/           strings of both languages match
├── TidepoolUITests/         screenshots of every tab, light and dark
├── .github/workflows/       tests on push, screenshots and IPA release on tag
├── CLAUDE.md                conventions for coding agents
├── README.md
└── LICENSE                  MIT, left out with --proprietary
```

## Showcase

`Showcase/` is a demo app with every module: forms and fields, calendar, a test mail sender, settings with app lock and export. CI takes its screenshots in light and dark on every run (artifact `screenshots`).

```sh
cd Showcase && xcodegen generate && open Showcase.xcodeproj
```

## Built on real apps

glass-skeleton is extracted from apps that ship on iPhones every day, among them [dispatch](https://github.com/SirOpolov/dispatch) (IMAP and SMTP mail) and [nightshift](https://github.com/SirOpolov/nightshift) (shift calendar). Only generic building blocks move into the package, app features stay in their apps.

## Requirements

- iOS 26, Xcode 26, Swift 5 language mode
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) for the Showcase and the template
- No third-party dependencies

## Contributing

Issues and pull requests are welcome. Keep it simple: free functions for logic with unit tests, thin views, doc blocks instead of comments, every string in English and German.

## Support

Buy me a coffee:

<p align="center">
  <a href="https://pay.msero.de"><img src="https://img.shields.io/badge/Donate-PayPal-111111?style=for-the-badge&logo=paypal&logoColor=white" alt="Donate with PayPal"></a>
</p>

## License

[MIT](LICENSE)
