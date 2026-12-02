# The baby bug checklist

Small bugs that show up in every new iPhone app, and the glass-skeleton piece that prevents each one. Use it as a review list for every new screen.

## Keyboard

| Bug | Fix |
|---|---|
| No way to hide the number pad | `.keyboardDismiss()`: one hide keyboard button floating above the keyboard. `FormSheet` has it built in. |
| Keyboard covers the field while scrolling | `.scrollDismissesKeyboard(.interactively)`, built into `FormSheet`. |
| Several buttons in the keyboard toolbar, each screen different | The hide button is the only one. Never add Done or Save above the keyboard. |
| Decimal key wrong for the region | `AmountInput` and `AmountField` take a comma or a dot on the decimal pad and show the separator of the app language. |
| "12" stays "12" in an amount field | `AmountInput` shows two decimals once the field is left, "12" reads "12,00". |

## Sheets and navigation

| Bug | Fix |
|---|---|
| Cancel and Save swap sides between screens | `FormSheet` puts them in `cancellationAction` and `confirmationAction`. |
| Typed text lost on an accidental swipe down | `FormSheet(isDirty:)` blocks the swipe and Cancel asks before discarding. |
| Save enabled with invalid input | `FormSheet(errors:)` disables Save, `ErrorText` shows why in the section footer. |
| Info sheet without a way to close it | `.doneButton()`. |
| Custom back buttons that break the swipe back gesture | Never hide or replace the system back button, push with `NavigationLink`. |
| Delete without asking | `FormSheet(onDelete:)` and `DangerSection` confirm first. |
| Delete confirmation pops up detached from the swiped row | Put the `confirmationDialog` on the row, not the list: `isPresented: isShowing($deleting, item.id)`. |

## Layout

| Bug | Fix |
|---|---|
| Values left aligned in one form, right aligned in another | `ValueField`, `AmountField` and `HexField`: label left, value right, monospaced digits. |
| Empty list with a lonely, left aligned sentence | `EmptyState`: symbol, title and message, all centred. |
| Settings rows without icons in one app, with in another | `SettingsLabel`. |
| Tap targets smaller than a finger | Swatches, calendar days and header buttons are at least 44 points. |

## Look

| Bug | Fix |
|---|---|
| Accent set in three places, alerts still blue | `.glassApp(brand)` tints every view and every window, also alerts and the lock screen. |
| Accent unreadable in light or dark mode | `glassGreen` and `accentSwatches` pass 4.5:1 contrast, checked by tests. |
| Theme switch with `preferredColorScheme` missing sheets and stalling UI tests | `.glassApp` sets the interface style on every window instead. |
| Text size setting that overrides accessibility sizes | Text size "System" leaves Dynamic Type alone, including the accessibility sizes. |
| Grey list background in a branded app | `Brand(background:)` and `.glassBackground()`. |

## Language

| Bug | Fix |
|---|---|
| Language switch needs a restart | `.glassApp` rebuilds the views with the new locale, `tr` reads the chosen language directly. |
| A German key missing | Tests compare the keys of both languages, in the package and in the template. |
| System dialogs in the old language | `.glassApp` also sets `AppleLanguages` for the next launch. |

## Privacy

| Bug | Fix |
|---|---|
| App switcher shows private data | `.appLock(cover: true)` puts a cover above the app and all sheets while inactive. |
| Face ID prompt loops after Cancel | `.appLock` asks once per return to the foreground and offers an Unlock button. |
| Locked out without a passcode | `authenticate` succeeds when the device has no passcode. |

## Data

| Bug | Fix |
|---|---|
| An update or a damaged file wipes all data on the next save | `JSONFileStore` never overwrites unreadable files, `loadJSONFile` copies one to `<name>.damaged.json` first. |
| Half written file after a crash | `saveJSONFile` and `JSONFileStore` write atomically. |

## Release

| Bug | Fix |
|---|---|
| Store screenshots made by hand | The template takes every tab in light and dark on tags, `-demo` and `-demoScheme` control the look. |
| Release build only on one machine | CI builds an unsigned IPA on every `v*` tag and publishes a GitHub release. |
