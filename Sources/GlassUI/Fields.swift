import SwiftUI
import UIKit

/// A form row with the label on the left and the value typed on the right, right aligned, so every value column
/// lines up.
public struct ValueField: View {
    private let title: LocalizedStringKey
    @Binding private var text: String
    private let prompt: String?
    private let keyboard: UIKeyboardType

    public init(_ title: LocalizedStringKey, text: Binding<String>, prompt: String? = nil, keyboard: UIKeyboardType = .default) {
        self.title = title
        _text = text
        self.prompt = prompt
        self.keyboard = keyboard
    }

    public var body: some View {
        LabeledContent(title) {
            TextField(title, text: $text, prompt: prompt.map { Text(verbatim: $0) })
                .keyboardType(keyboard)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
        }
    }
}

/// A text field for an amount that fills like a cash register: digits shift in from the right, the number pad needs
/// no decimal key and the cursor never has to move. `text` holds the amount as `parseCents` reads it.
public struct AmountInput: View {
    private let title: LocalizedStringKey
    @Binding private var text: String

    public init(_ title: LocalizedStringKey, text: Binding<String>) {
        self.title = title
        _text = text
    }

    public var body: some View {
        TextField(title, text: Binding(get: { parseCents(text).map { amountText($0) } ?? text }, set: { text = shiftedAmount($0) }), prompt: Text(verbatim: "0"))
            .keyboardType(.numberPad)
            .multilineTextAlignment(.trailing)
            .monospacedDigit()
    }
}

/// A form row with a label, an `AmountInput` and the currency symbol behind it.
public struct AmountField: View {
    private let title: LocalizedStringKey
    @Binding private var text: String
    private let currency: String

    public init(_ title: LocalizedStringKey, text: Binding<String>, currency: String) {
        self.title = title
        _text = text
        self.currency = currency
    }

    public var body: some View {
        LabeledContent(title) {
            HStack(spacing: 4) {
                AmountInput(title, text: $text)
                Text(verbatim: currencySymbol(currency))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// A form row for a "#RRGGBB" colour code with a preview dot, monospaced and right aligned.
public struct HexField: View {
    private let title: LocalizedStringKey
    @Binding private var text: String

    public init(_ title: LocalizedStringKey, text: Binding<String>) {
        self.title = title
        _text = text
    }

    public var body: some View {
        LabeledContent(title) {
            HStack(spacing: 8) {
                TextField(title, text: $text, prompt: Text(verbatim: "#RRGGBB"))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .font(.body.monospaced())
                    .multilineTextAlignment(.trailing)
                Circle()
                    .fill(isHex(text) ? Shade(text).color : Color.clear)
                    .overlay {
                        Circle()
                            .strokeBorder(.secondary.opacity(0.4))
                    }
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)
            }
        }
    }
}
