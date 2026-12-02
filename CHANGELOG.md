# Changelog

## 0.3.0 Vault

- `unseal` returns texts that only start with "sealed:" but hold no sealed data as they are
- `sealData`, `isSealed` and `openSealed` take a `format` name, so apps keep reading sealed files of their own format
- `openSealed` refuses files with more than `maximumRounds` PBKDF2 rounds
- `LockScreen`, `PrivacyCover` and `.appLock` show the brand background when the brand has one
- `glassVersion` and the Showcase version follow the release

## 0.2.0 Anchor

- `isShowing` binding helper so swipe delete confirmations anchor at their row
- `FormSheet` anchors its delete confirmation at the Delete button
- Amounts are typed as written on the decimal pad with `typedAmount` and shown with two decimals after editing with `completedAmount`. Replaces the cash register `shiftedAmount`
- `MenuTile` for start menu grids
- `loadJSONFile` and `saveJSONFile` for a single JSON file that is kept as `<name>.damaged.json` when it cannot be read
- UI tests get ten minutes on a cold simulator

## 0.1.0 Springjump

- `GlassCore`: live language switch with `tr`, `Shade` colours with hex and WCAG contrast, cash register amounts, Keychain
- `GlassUI`: `Brand` and `.glassApp`, `FormSheet`, hide keyboard button, value, amount and hex fields, empty state, toast, settings sections
- `GlassCalendar`: ISO date logic, month grid with fill and fill text colours, mini months, year grid, month header and month field
- `GlassLock`: Face ID, Touch ID or passcode lock with privacy cover above every sheet
- `GlassMail`: TLS connection, SMTP and IMAP clients, MIME builder and parser
- `GlassStorage`: JSON file store, field sealing, password sealed files, record merge
- `GlassExport`: PDF and PNG rendering, report page, export sheet
- Showcase app with screenshots in light and dark
- App template and `scripts/new-app.sh`
- Baby bug checklist

## 0.0.1 Blueprint

- README, MIT license, logo and roadmap
