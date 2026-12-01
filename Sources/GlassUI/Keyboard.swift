import SwiftUI
import UIKit

extension View {
    /// Exactly one button above the keyboard: the hide keyboard symbol. It hides the keyboard of whichever field is
    /// focused and never saves or closes anything. Add it once per screen or sheet, `FormSheet` already has it.
    public func keyboardDismiss() -> some View {
        modifier(KeyboardDismiss())
    }
}

/// Hides the keyboard of whichever field is focused.
@MainActor
public func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}

struct KeyboardDismiss: ViewModifier {
    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom) {
                if visible {
                    HStack {
                        Spacer()
                        Button(glassText("Hide Keyboard"), systemImage: "keyboard.chevron.compact.down") {
                            hideKeyboard()
                        }
                        .labelStyle(.iconOnly)
                        .font(.title3)
                        .frame(minWidth: 44, minHeight: 44)
                        .buttonStyle(.glass)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                visible = true
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                visible = false
            }
    }
}
