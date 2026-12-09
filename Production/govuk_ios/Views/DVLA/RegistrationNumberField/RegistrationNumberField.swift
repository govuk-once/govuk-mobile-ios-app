import SwiftUI

/// A registration number (number plate) text input with built-in sanitisation and a clear button.
struct RegistrationNumberField: View {
    @Binding var text: String
    var maxCharacters: Int = 7
    var accessibilityLabel = String(localized: .DVLA.enterNumberPlateLabel)

    private var spelledOutText: Text {
        var attributed = AttributedString(text.lowercased()) // lowercased avoids "cap" announcement
        attributed.accessibilitySpeechSpellsOutCharacters = true
        return Text(attributed)
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            TextField("", text: $text)
                .multilineTextAlignment(.center)
                .font(.govUK.vehicleRegistrationInputFieldText)
                .tint(.primary)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                .registrationNumberKeyboard()
                .accessibilityValue(spelledOutText)
                .accessibilityLabel(accessibilityLabel)
                .onChange(of: text) { newValue in
                    let sanitized = RegistrationNumberFormatter.sanitize(
                        newValue,
                        maxAlphanumerics: maxCharacters
                    )
                    if text != sanitized {
                        text = sanitized
                    }
                }

            if !text.isEmpty {
                clearButton
                    .padding(.trailing, 4)
            }
        }
        .frame(minHeight: 44)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: text.isEmpty)
    }

    private var clearButton: some View {
        Button {
            text = ""
            announceTextCleared()
        } label: {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(.primary)
                .offset(y: -3)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(.DVLA.clearTextAccessibilityLabel)
        .transition(.opacity.combined(with: .scale))
    }
    private func announceTextCleared() {
        let message = NSAttributedString(
            string: String(localized: .DVLA.textClearedAnnouncement),
            attributes: [
                .accessibilitySpeechQueueAnnouncement: true
            ]
        )
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1,
            execute: {
                UIAccessibility.post(notification: .announcement, argument: message)
            }
        )
    }
}

/// Configures the keyboard for registration number entry: uppercase, ASCII-only, no autocorrect.
private struct RegistrationNumberModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .textInputAutocapitalization(.characters)
            .keyboardType(.asciiCapable)
            .autocorrectionDisabled()
    }
}

extension View {
    func registrationNumberKeyboard() -> some View {
        modifier(RegistrationNumberModifier())
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var text = "AB12 CDE"
        var body: some View {
            RegistrationNumberField(text: $text)
                .padding()
        }
    }
    return PreviewWrapper()
}
