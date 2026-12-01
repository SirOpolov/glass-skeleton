import SwiftUI

extension View {
    /// Shows `text` as a glass capsule at the bottom for 2.5 seconds, or until it is tapped, with a success haptic.
    /// Set `text` to show a toast, it goes back to nil when the toast hides.
    public func toast(_ text: Binding<String?>) -> some View {
        modifier(Toast(text: text))
    }
}

struct Toast: ViewModifier {
    @Binding var text: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                ZStack {
                    if let text {
                        Text(verbatim: text)
                            .font(.subheadline.weight(.medium))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .glassEffect(.regular, in: .capsule)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 60)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .onTapGesture {
                                self.text = nil
                            }
                            .accessibilityAddTraits(.isStaticText)
                    }
                }
                .animation(.spring(duration: 0.3), value: text)
            }
            .sensoryFeedback(.success, trigger: text) { _, new in new != nil }
            .task(id: text) {
                guard text != nil else { return }
                do {
                    try await Task.sleep(for: .seconds(2.5))
                    text = nil
                } catch {
                    return
                }
            }
    }
}
